namespace :generate do
  desc "Генерирует N финтранзакций и проводки через insert_all"
  task :bulk_fin_data, [ :count, :batch_size ] => :environment do |_, args|
    count = args[:count].to_i
    batch_size = args[:batch_size].to_i.nonzero? || 2000

    raise "Укажи количество: rake generate:bulk_fin_data[100000]" if count.zero?
    raise "Максимальный размер батча — 5000" if batch_size > 5000

    puts "Генерация #{count} транзакций и проводок через insert_all (батч: #{batch_size})..."

    Generator::BulkFinData.call(count, batch_size)
  end
end
