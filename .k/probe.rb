require 'yard'
YARD::Logger.instance.level = 4
YARD::Parser::SourceParser.parser_type = :ruby18 if ENV['LEGACY']
CASES = <<'X'.split("\n---\n")
raise Foo
---
raise Foo, "x"
---
raise(Foo, "x")
---
raise(Foo)
---
raise (Foo), "x"
---
raise (Foo)
---
raise ::Foo, "x"
---
raise ::Foo::Bar.new("x")
---
raise Foo::Bar::Baz, "x", caller
---
raise Foo.new("x") { |e| e.a }
---
raise(Foo.new("x") { |e| e.a })
---
raise Foo.new "x"
---
raise Foo::new("x")
---
raise Foo::new("x"), "y"
---
raise Foo.new
---
raise Foo.new, "x"
---
raise Foo.new("x"), "y"
---
raise Foo&.new("x")
---
raise Foo.new("x").tap { |e| e.a }
---
raise Foo.new("x").foo, "y"
---
raise Foo.new.new
---
raise Foo::bar, "x"
---
raise Foo::Bar("x"), "y"
---
raise Foo[1]
---
raise Foo[1], "x"
---
raise Foo[1].new("x")
---
raise Foo.exception("x")
---
raise Foo.exception("x"), "y"
---
raise Foo.exception("x"), cause: nil
---
raise x ? Foo : Bar
---
raise x ? Foo : Bar, "x"
---
raise((x ? Foo : Bar), "x")
---
raise x || Foo, "x"
---
raise Foo || Bar, "x"
---
raise *args
---
raise(*args)
---
raise Foo, *args
---
raise(Foo, *args)
---
raise *args, "x"
---
raise(*args, **opts)
---
raise Foo, **opts
---
raise Foo.new(*args)
---
raise Foo.new(*args), cause: e
---
raise Foo, <<-T
  x
T
---
raise Foo.new(<<-T)
  x
T
---
raise Foo.new(<<-T), cause: nil
  x
T
---
raise <<-T
  x
T
---
raise "msg"
---
raise "msg", cause: e
---
raise "msg #{x}", cause: e
---
raise Foo, "x", cause: e
---
raise Foo, cause: e
---
raise(Foo.new("x"), cause: e)
---
raise cause: e
---
raise(cause: e)
---
raise e
---
raise e, "x"
---
raise(e, "x")
---
raise e.class, "x"
---
raise e.class.new("x")
---
raise @e
---
raise @@e
---
raise $e
---
raise $!
---
raise $!, "x"
---
raise $!, "x", $!.backtrace
---
raise @e, "x"
---
raise self
---
raise self, "x"
---
raise nil, "x"
---
raise self.class::Foo
---
raise self.class::Foo, "x"
---
raise self.class::Foo.new("x")
---
raise klass::Foo, "x"
---
raise @k::Foo.new
---
raise self.new("x")
---
raise new
---
raise new("x"), "y"
---
raise klass.new
---
raise :sym, "x"
---
raise [Foo][0], "x"
---
raise ->{}, "x"
---
raise(&b)
---
raise()
---
raise
---
raise foo.bar
---
raise foo.bar, "x"
---
raise Foo(1), "x"
---
raise (e = Foo), "x"
---
raise e = Foo
---
raise e = Foo, "x"
---
raise Foo if x
---
raise Foo, "x" unless x
---
raise e, "x"
raise Foo, "y"
---
raise @e
raise Foo
---
raise Foo.new("x")
raise Bar
---
raise Class.new(Foo), "x"
---
raise Class.new(Foo)
---
raise Foo ,"x"
---
raise Foo,
  "x"
---
raise Foo.
  new("x")
---
raise Foo \
  .new("x"), cause: nil
---
raise Struct.new(:a).new(1)
---
raise Foo.new("x"); bar
---
raise FOO_ERRORS.fetch(1), "x"
---
raise super
---
raise yield, "x"
---
raise const_get(:A), "x"
---
raise Errno::ENOENT, "x"
---
raise ::Foo.new("x"), "y"
---
raise __method__, "x"
X
cur = nil
CASES.each_with_index do |c, i|
  begin
    YARD::Registry.clear
    YARD::Parser::SourceParser.parse_string("class T\ndef m\n#{c.chomp}\nend\nend\n", :ruby)
    o = YARD::Registry.at('T#m')
    r = o ? (o.tag(:raise) ? o.tags(:raise).map { |t| t.types.inspect }.join : '-') : 'NO OBJ'
  rescue Exception => e
    r = "EXC #{e.class} #{e.message}"
  end
  puts "%-45s => %s" % [c.chomp.gsub("\n", ' \n '), r]
end
