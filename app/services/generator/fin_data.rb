require 'parallel'
require 'concurrent'
require 'ruby-progressbar'

module Generator
  class FinData
    OPERATION_TYPES = %i[deposit withdrawal transfer]

    def self.call(count)
      new.call(count)
    end

    def call(count)
      success_counter = Concurrent::AtomicFixnum.new(0)
      failure_counter = Concurrent::AtomicFixnum.new(0)
      progress = ProgressBar.create(total: count, format: "%t: |%B| %c/%C (%p%)", throttle_rate: 0.1)

      Parallel.each(1..count, in_threads: 8) do |_|
        params = generate_params
        result = FinTransactions::Scenarios::Create.new(params).call

        if result.success?
          success_counter.increment
        else
          failure_counter.increment
          Rails.logger.warn("Ошибка генерации: #{result.failure.inspect}")
        end

        progress.increment
      end

      puts "\n✅ Успешно создано: #{success_counter.value}"
      puts "❌ Ошибок: #{failure_counter.value}"
    end

    private

    def generate_params
      operation_type = OPERATION_TYPES.sample
      {
        operation_type: operation_type,
        amount: rand(10.0..1000.0).round(2),
        currency: "USD",
        external_id: "ext-#{SecureRandom.hex(4)}",
        source_service: "test_seed",
        source_account_id: SecureRandom.uuid,
        destination_account_id: SecureRandom.uuid,
        sender_account_id: SecureRandom.uuid,
        receiver_account_id: SecureRandom.uuid
      }.select { |k, _| FinTransaction.column_names.include?(k.to_s) }
    end
  end
end
