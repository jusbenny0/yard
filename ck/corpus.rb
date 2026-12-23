$:.unshift File.expand_path('../lib', __dir__); require 'yard'; require_relative 'base_factory'; require 'set'
YARD::Logger.instance.level=5 rescue YARD::Logger.instance.level=4
B=YARD::Tags::BaseFactory.new; $diff=Hash.new; $n=0
def sh(t); return t if t.is_a?(String); r=[t.name,t.types,t.text]; r+=[:default,t.defaults] if t.respond_to?(:defaults); r+=[:pair,sh(t.pair)] if t.respond_to?(:pair)&&t.pair; r; end
module Cmp
 %i[parse_tag_with_types parse_tag_with_types_and_name parse_tag_with_types_and_title parse_tag_with_types_name_and_default parse_tag_with_options].each{|m| define_method(m){|tn,x|
  $n+=1; g=lambda{|&k| begin; sh(k.call); rescue YARD::Tags::TagFormatError; 'DROPPED'; rescue =>e; "EXC #{e.class}"; end}
  if self.class==YARD::Tags::DefaultFactory && x && x=~/["']/
   s=x.dup; b=g.call{B.send(m,tn,s.dup)}; me=self; f=g.call{ me.method(m).super_method.call(tn,s.dup)}
   $diff[[tn.to_s,s]]||=[b,f] if b!=f
  end
  super(tn,x)}}
end
YARD::Tags::DefaultFactory.prepend(Cmp)
# BaseFactory inherits the prepended module but overrides every method; it never reaches Cmp through super
tot={}
Dir["#{ARGV[0]}/*"].select{|d|File.directory?(d)}.sort.each{|d| $diff.clear; $n=0; YARD::Registry.clear
 begin; YARD.parse(Dir["#{d}/{lib,app,ext}/**/*.{rb,c}"].select{|f|File.file?(f)}); rescue Exception=>e; warn "#{d}: #{e.class} #{e.message[0,80]}"; end
 c=$diff.values.map{|b,f| f=='DROPPED' ? (b=='DROPPED' ? :dd : :NOWDROPPED) : b=='DROPPED' ? :recovered : (f.flatten.include?(nil)||true) && (f[1] ? :types_kept_or_new : :types_removed)}.tally
 puts "### #{File.basename(d)} tags=#{$n} changed=#{$diff.size} #{c}"
 $diff.each{|(t,s),(b,f)| puts "@#{t} #{s.inspect[0,260]}\n   b #{b.inspect[0,260]}\n   f #{f.inspect[0,260]}"}}
