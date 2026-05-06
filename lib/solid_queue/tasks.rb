namespace :solid_queue do
  desc "Install Solid Queue"
  task :install do
    Rails::Command.invoke :generate, [ "solid_queue:install" ]
  end

  desc "start solid_queue supervisor to dispatch and process jobs"
  task start: :environment do
    SolidQueue::Supervisor.start
  end

  desc "validate the Solid Queue configuration for the current Rails env without starting any process"
  task check: :environment do
    configuration = SolidQueue::Configuration.new

    if configuration.valid?
      puts "Solid Queue configuration is valid."
    else
      warn "Invalid Solid Queue configuration:"
      configuration.errors.full_messages.each { |m| warn "  #{m}" }
      exit 1
    end
  end
end
