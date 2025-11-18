namespace :generate do
  desc "Generates fin transactions with its entries"
  task :fin_data, [ :count ] => :environment do |_, args|
    count = args[:count].to_i
    raise "Setup number of generated records: rake generate:fin_data[1000]" if count.zero?

    puts "Generate #{count} transactions..."

    Generator::FinData.call(count)
  end
end
