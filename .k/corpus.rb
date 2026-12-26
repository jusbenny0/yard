require 'yard'
YARD::Logger.instance.level = 4
YARD::Parser::SourceParser.parser_type = :ruby18 if ENV['LEGACY']
root = ARGV[0]
Dir.chdir(root)
Dir["**/*.rb"].sort.each do |f|
  begin
    YARD::Registry.clear
    YARD::Parser::SourceParser.parse(f, [], 4)
    YARD::Registry.all(:method).sort_by { |m| m.path }.each { |m| m.tags(:raise).each { |t| puts "#{f} #{m.path} #{t.types.inspect}" } }
  rescue Exception => e
    puts "EXC #{f} #{e.class}"
  end
end
