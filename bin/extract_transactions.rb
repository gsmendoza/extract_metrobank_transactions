#!/usr/bin/env ruby
require 'csv'
require 'date'

def parse_file(path)
  lines = File.readlines(path, chomp: true)
  transactions = []

  i = 0
  while i < lines.size - 1
    line1 = lines[i]
    line2 = lines[i + 1]

    # Look for lines with a transaction pattern and a following amount line
    if line1 =~ /(.*)\s+([A-Z][a-z]{2} \d{2}, \d{4})\s+\d{2}:\d{2}:\d{2} [AP]M\s+([A-Z][a-z]{2} \d{2}, \d{4})\s+\d{2}:\d{2}:\d{2} [AP]M\s+\d{10}/ &&
       line2.strip.start_with?('PHP')

      memo = $1.strip
      txn_date_str = $2.strip
      date = Date.strptime(txn_date_str, '%b %d, %Y').strftime('%Y-%m-%d')

      amount_str = line2.strip.sub('PHP', '').strip
      amount = amount_str.delete(',').gsub(/[()]/, '')
      amount = "-#{amount}" if amount_str.include?('(')

      transactions << [memo, date, amount]
      i += 2
    else
      i += 1
    end
  end

  transactions
end

def write_csv(rows, output_path = 'output.csv')
  CSV.open(output_path, 'w') do |csv|
    csv << ['Memo', 'Date', 'Outflow']
    rows.each { |row| csv << row }
  end
end

if ARGV.empty?
  puts "Usage: ruby extract_transactions.rb path/to/file.txt"
  exit 1
end

input_path = ARGV[0]
unless File.exist?(input_path)
  puts "File not found: #{input_path}"
  exit 1
end

rows = parse_file(input_path)
write_csv(rows)

puts "✅ Extracted #{rows.size} transactions to output.csv"
