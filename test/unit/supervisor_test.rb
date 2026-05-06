# frozen_string_literal: true

require "test_helper"

class SupervisorTest < ActiveSupport::TestCase
  setup do
    @previous_logger = SolidQueue.logger
    SolidQueue.logger = ActiveSupport::Logger.new(nil)
  end

  teardown do
    SolidQueue.logger = @previous_logger
  end

  test "Supervisor.start logs and reports invalid configuration before aborting" do
    invalid_options = {
      skip_recurring: true,
      workers: [ { queues: "background", threads: 50, polling_interval: 10 } ]
    }

    SolidQueue.logger.expects(:error).with(regexp_matches(/Invalid Solid Queue configuration:.*database connection pool/m))

    Rails.error.expects(:report).with(
      instance_of(SolidQueue::InvalidConfigurationError),
      handled: false,
      source: "solid_queue"
    )

    error = assert_raises(SystemExit) do
      capture_io { SolidQueue::Supervisor.start(**invalid_options) }
    end
    assert_equal 1, error.status
  end
end
