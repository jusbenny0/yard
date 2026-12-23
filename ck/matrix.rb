$:.unshift File.expand_path('../lib', __dir__); require 'yard'; require_relative 'base_factory'
B=YARD::Tags::BaseFactory.new; F=YARD::Tags::DefaultFactory.new
# naive alternative: ignore quotes entirely outside of the list
src=File.read(File.join(__dir__,'base_factory.rb')).sub('class BaseFactory','class AltFactory').sub(%q{if (c == '"'},%q{if level > 0 && (c == '"'})
eval(src); A=YARD::Tags::AltFactory.new
def sh(t); return t if t.is_a?(String); r=[t.name,t.types,t.text]; r+=[:default,t.defaults] if t.respond_to?(:defaults); r+=[:pair,sh(t.pair)] if t.respond_to?(:pair)&&t.pair; r; end
def run(f,m,x); sh(f.send(m,'t',x.dup)); rescue YARD::Tags::TagFormatError=>e; "DROPPED"; rescue =>e; "EXC #{e.class}"; end
IN=[
 %q{},%q{   },%q{""},%q{''},%q{"" [String] x},%q{"a"},%q{'a'},%q{"yes" or "no"},%q{'yes' or 'no'},%q{"yes", "no"},%q{"yes" | "no"},%q{"a b c"},%q{"a b" text},
 %q{["a", "b"] text},%q{["a", "b"] "x" or 'y'},%q{['a','b'] it's the user's},%q{<"a", 'b'> t},%q{("a") t},%q{{"k" => String} opts "x"},%q{[{"k" => String}] opts "x"},%q{[Hash{"k" => Array<"a", 'b'>}] o "q"},
 %q{["a, b", ("c")] n "d"},%q{[:"a b", :'c'] n t},%q{[:a, :b] n 't'},%q{["]", '['] n t},%q{["a] n "b"},%q{['a] n it's},%q{[String] "n" "t"},%q{[String] n "t" (x)},%q{[String] "t"},%q{[String]"t"},
 %q{name "r" or "w"},%q{name [String] "r" or "w"},%q{name ["r", "w"] the "m"},%q{"name" [String] the "m"},%q{'name' ['r'] 'm'},%q{"a b" [String] t},%q{"a b" 'c d' [String] t},%q{name "x" [String] t},%q{na"m"e [String] t},%q{name"x y" [String] t},%q{name "x y}, %q{name "x},%q{name it's},%q{name it's the user's},%q{user's name, or the group's name},%q{user's [String] the user's},%q{don't [String] x},%q{name's [String] x},%q{users' [Array] the users' x},
 %q{"yes" (or "no") x},%q{'yes' (default)},%q{"some text" (note) x},%q{yes (or no) x},%q{some text (note) x},%q{"<br>" tags},%q{'[x]' t},%q{"(a)" (b) t},%q{"a" <b>x</b>},%q{"a"[0]},%q{name "<br>" t},%q{name ("d") "t"},%q{name [String] ("d") "t"},%q{name ('a') it's a user's},%q{"X-Id" ("d") t},%q{"X-Id" [String] ("d") "t"},
 %Q{"yes"\n  or "no"},%Q{name "yes"\n  or "no"},%Q{"a\nb" [String] t},%Q{[String] n "a\n  b" 'c'},%Q{user's\nname's},%Q{"a"\n[String] t},%Q{\n"a" b},%Q{["a",\n "b"] n "t"},
 %q{a > "b" x},%q{-> "b"},%q{) "b"},%q{a) "b" [String]},%q{"a" > "b"},%q{=> "b"},%q{"a", 'b' [String]},%q{ "lead" x},%Q{\t'lead' x},%q{:a, 'b' or "c"},%q{nil or "x"},%q{"é" [String] ü},%q{[#<<, "a"] o "t"},%q{[#read] o 't'},%q{"a'b" c'd},%q{'"' or "'"},%q{"\"" x}]
n=0
IN.each{|x| [:parse_tag_with_types,:parse_tag_with_types_and_name,:parse_tag_with_types_name_and_default,:parse_tag_with_options,:parse_tag_with_types_and_title].each{|m|
 y=m==:parse_tag_with_options ? "opts #{x}" : x
 b,f,a=[B,F,A].map{|o|run(o,m,y)}
 n+=1
 next if b==f&&f==a
 puts "#{m.to_s.sub('parse_tag_with_','')} #{y.inspect}\n   base #{b.inspect}\n   fix  #{b==f ? '=' : f.inspect}#{"\n   alt  #{a.inspect}" if a!=f}"}}
puts "TOTAL #{n}"
puts "== full docstring"
[ %q{@overload f(a, b = "x")}+"\n  @param a \"r\" or \"w\"\n  @return \"yes\"", %q{@yieldparam io "x" or 'y'}, %q{@yieldreturn "a" 'b'}, %q{@raise "a" if x}, %q{@return "some text" (note)},%q{@param "a"},%q{@option o "k" ["a","b"] ("a") it's 'q'}].each{|s| [B,F].each{|o| YARD::Tags::Library.instance.factory=o; d=YARD::DocstringParser.new.parse(s).to_docstring; w=lambda{|t| [t.tag_name,sh(t),(t.tags.map(&w) if t.respond_to?(:tags))]}; puts "#{o.class.name[/\w+$/]} #{s.inspect} => #{d.tags.map(&w).inspect}"}}
puts "== directives"
["# @!method f(x = \"a\")\n#   @return \"a\" or \"b\"","# @!attribute [r] foo\n#   @return ['a'] 'b'","# @!attribute \"foo\" x","# @!method \"foo\""].each{|s| [B,F].each{|o| YARD::Tags::Library.instance.factory=o; YARD::Registry.clear; YARD::Parser::SourceParser.parse_string("class A\n#{s}\nend"); puts "#{o.class.name[/\w+$/]} #{s.inspect} => #{YARD::Registry.all(:method).map{|m|[m.path,m.docstring.tags.map{|t|[t.tag_name,sh(t)]}]}.inspect}"}}
