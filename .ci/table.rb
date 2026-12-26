$:.unshift File.expand_path('lib')
require 'stringio'
require 'yard'
include YARD
log.level = Logger::ERROR rescue log.level = :error
if ENV['LEGACY']
  Parser::SourceParser.parser_type = :ruby18
end
DATA.each_line do |l|
  l = l.chomp
  Registry.clear
  out = StringIO.new
  log.io = out
  Parser::SourceParser.parse_string("class T\ndef m(e, k, *args)\n#{l}\nend\nend")
  m = Registry.at('T#m')
  t = m && m.tag(:raise)
  puts "#{l.ljust(48)} => #{t ? t.types.inspect : 'nil'}#{'  LOG: ' + out.string.lines.first.to_s.strip unless out.string.empty?}"
end
__END__
raise Foo
raise(Foo)
raise ::Foo
raise ::Foo, "x"
raise ::Foo::Bar.new("x")
raise Foo, "x"
raise(Foo, "x")
raise Foo, "x", caller
raise Foo, cause: e
raise Foo, *args
raise A::B.new("x")
raise A::B.new "x"
raise Foo::new("x")
raise Foo.new, cause: e
raise Foo.new("x"), "y"
raise Foo unless x
raise Foo, "x" if x
raise Foo::bar
raise Foo::bar, "x"
raise Foo.bar, "x"
raise Foo("x"), "y"
raise self.class::Error
raise self.class::Error, "x"
raise self.class::Error.new("x")
raise e::Error, "x"
raise Class.new(Foo), "x"
raise Class.new(Foo)
raise e
raise e, "x"
raise(e, "x")
raise e.class
raise e.class, "x"
raise @error
raise @error, "x"
raise @@error
raise $!
raise $!, "x"
raise self
raise k.new
raise k.new("x"), "y"
raise @k.new
raise new
raise new("x")
raise new("x"), "y"
raise self.class.new("x")
raise *args
raise "x"
raise "x", cause: e
raise(x ? Foo : Bar)
raise x ? Foo : Bar, "x"
raise k[:x], "x"
raise [Foo], "x"
raise nil, "x"
raise()
raise (Foo), "x"
raise
