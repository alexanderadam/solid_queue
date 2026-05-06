# frozen_string_literal: true

require "thor"

module SolidQueue
  class Cli < Thor
    class_option :config_file, type: :string, aliases: "-c",
      desc: "Path to config file (default: #{Configuration::DEFAULT_CONFIG_FILE_PATH}).",
      banner: "SOLID_QUEUE_CONFIG"

    class_option :mode, type: :string, enum: %w[ fork async ],
      desc: "Whether to fork processes for workers and dispatchers (fork) or to run these in the same process as the supervisor (async) (default: fork).",
      banner: "SOLID_QUEUE_SUPERVISOR_MODE"

    class_option :recurring_schedule_file, type: :string,
      desc: "Path to recurring schedule definition (default: #{Configuration::DEFAULT_RECURRING_SCHEDULE_FILE_PATH}).",
      banner: "SOLID_QUEUE_RECURRING_SCHEDULE"

    class_option :skip_recurring, type: :boolean,
      desc: "Whether to skip recurring tasks scheduling",
      banner: "SOLID_QUEUE_SKIP_RECURRING"

    def self.exit_on_failure?
      true
    end

    desc :start, "Starts Solid Queue supervisor to dispatch and perform enqueued jobs. Default command."
    default_command :start

    def start
      SolidQueue::Supervisor.start(**options.symbolize_keys)
    end

    desc :check, "Validates the queue and recurring task configuration without starting any process."
    long_desc <<~DESC
      Loads the Solid Queue configuration files for the current Rails environment
      and validates them. Reports every problem (missing job classes, unsupported
      cron schedules, mis-sized thread pools, etc.) and exits with a non-zero
      status if any are found.

      Suitable for running before `bin/jobs` (or `systemctl start ...`) in a
      deploy script to fail fast on configuration mistakes.
    DESC
    def check
      configuration = SolidQueue::Configuration.new(**options.symbolize_keys)

      if configuration.valid?
        say "Solid Queue configuration is valid."
        say "  workers:    #{count_processes(configuration, :worker)}"
        say "  dispatchers: #{count_processes(configuration, :dispatcher)}"
        say "  schedulers:  #{count_processes(configuration, :scheduler)}"
      else
        say "Invalid Solid Queue configuration:", :red
        configuration.errors.full_messages.each { |m| say "  #{m}", :red }
        exit 1
      end
    end

    no_commands do
      def count_processes(configuration, kind)
        configuration.configured_processes.count { |p| p.kind == kind }
      end
    end
  end
end
