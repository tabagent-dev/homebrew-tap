#!/usr/bin/env ruby
# frozen_string_literal: true

require "fileutils"
require "fiddle/import"

module TabagentNativeProcess
  extend Fiddle::Importer
  dlload "/usr/lib/libproc.dylib"
  extern "int proc_pidpath(int, void*, unsigned int)"
end

# Shared install mutex for the Homebrew Cask and the in-app updater.
# The lock path and flock are the same one desktop/host/src/update.rs acquires.
# hold! keeps the descriptor in a process global so a Cask preflight can
# continue into the install without dropping the lock. A one-shot process
# check is not this mutex.
module TabagentInstallLock
  OFFSET = 0xcbf29ce484222325
  PRIME = 0x00000100000001b3
  MASK = (1 << 64) - 1

  module_function

  def fnv1a_hex(text)
    hash = OFFSET
    text.each_byte do |byte|
      hash ^= byte
      hash = (hash * PRIME) & MASK
    end
    format("%016x", hash)
  end

  def canonical_app(app_path)
    path = File.expand_path(app_path.to_s)
    return File.realpath(path) if File.exist?(path)

    path
  end

  def lock_path(app_path)
    canonical = canonical_app(app_path)
    File.join(File.dirname(canonical), ".TabAgent.update.#{fnv1a_hex(canonical)}.lock")
  end

  def product_binaries(app_path)
    root = File.join(canonical_app(app_path), "Contents", "MacOS")
    %w[TabAgent tabagent-desktop-hostd bin/tabagent].map { |name| File.join(root, name) }
  end

  def same_binary?(command_part, binary)
    return true if command_part == binary
    return false unless File.exist?(command_part)

    File.realpath(command_part) == binary
  rescue StandardError
    false
  end

  def running_product_pids(app_path)
    binaries = product_binaries(app_path)
    pids = []
    IO.popen(%w[ps -ax -o pid=], "r") do |io|
      io.each_line do |line|
        stripped = line.strip
        next if stripped.empty?

        pid = Integer(stripped, 10)
        next if pid <= 1 || pid == Process.pid
        buffer = Fiddle::Pointer.malloc(4096)
        next unless TabagentNativeProcess.proc_pidpath(pid, buffer, 4096).positive?
        command = buffer.to_s

        binaries.each do |binary|
          if same_binary?(command, binary)
            pids << pid
            break
          end
        end
      end
    end
    pids
  end

  def hold!(app_path)
    path = lock_path(app_path)
    FileUtils.mkdir_p(File.dirname(path))
    file = File.open(path, File::RDWR | File::CREAT, 0o600)
    file.chmod(0o600)
    unless file.flock(File::LOCK_EX | File::LOCK_NB)
      file.close
      raise "another update transaction is replacing the same TabAgent Service; replacement aborted"
    end
    file.truncate(0)
    file.write(%({"pid":#{Process.pid},"entry":"homebrew"}\n))
    file.flush
    running = running_product_pids(app_path)
    unless running.empty?
      file.flock(File::LOCK_UN)
      file.close
      raise "TabAgent Service management window, background host, or CLI is still running: quit these components before installing or upgrading; replacement aborted"
    end
    $tabagent_install_lock = file
    file
  end
end

if $PROGRAM_NAME == __FILE__
  command = ARGV.shift
  app = ARGV.shift
  begin
    case command
    when "--print-lock"
      puts TabagentInstallLock.lock_path(app)
    when "--hold"
      TabagentInstallLock.hold!(app)
      $stdout.puts "holding"
      $stdout.flush
      $stdin.read
    when "--try"
      TabagentInstallLock.hold!(app)
      puts "acquired"
    else
      warn "usage: tabagent_install_lock.rb --print-lock|--hold|--try APP"
      exit 2
    end
  rescue StandardError => error
    warn error.message
    exit 1
  end
end
