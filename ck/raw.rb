# raw scan independent of the YARD parser hook
$:.unshift File.expand_path('../lib', __dir__); require 'yard'; require_relative 'base_factory'
B=YARD::Tags::BaseFactory.new; F=YARD::Tags::DefaultFactory.new
def sh(t); r=[t.name,t.types,t.text]; r+=[sh(t.pair)] if t.respond_to?(:pair)&&t.pair; r; end
def run(f,m,x); sh(f.send(m,'t',x.dup)); rescue YARD::Tags::TagFormatError; 'DROPPED'; rescue =>e; "EXC #{e.class}"; end
M={'param'=>:parse_tag_with_types_and_name,'yieldparam'=>:parse_tag_with_types_and_name,'attr'=>:parse_tag_with_types_and_name,'option'=>:parse_tag_with_options}
seen={}; n=q=0
raise 'selfcheck' if run(B,:parse_tag_with_types,'"a" or "b"')==run(F,:parse_tag_with_types,'"a" or "b"')
Dir["#{ARGV[0]}/**/*.{rb,c,rake,erb,cr}"].select{|f|File.file?(f)}.each{|p| ls=File.binread(p).force_encoding('UTF-8').scrub.lines
 ls.each_with_index{|l,i| next unless l=~/^(\s*(?:#|\*)+)(\s*)@(param|return|raise|yieldparam|yieldreturn|yield|option|attr)\s+(.*)$/
  pre=$1.size+$2.size; t=$3; x=$4; n+=1; j=i+1
  while ls[j]&&ls[j]=~/^\s*(?:#|\*)+(\s*)(\S.*)$/&&$~.begin(2)>pre; x+="\n  "+$2; j+=1; end
  next unless x=~/["']/; q+=1; m=M[t]||:parse_tag_with_types; b=run(B,m,x); f=run(F,m,x); next if b==f||seen[[t,x]]; seen[[t,x]]=1
  puts "#{f=='DROPPED'&&b!='DROPPED' ? 'NOWDROPPED' : 'chg'} #{p.split('/')[1]} @#{t} #{x.inspect[0,230]}\n   b #{b.inspect[0,260]}\n   f #{f.inspect[0,260]}"}}
puts "### raw tags=#{n} withquote=#{q} changed=#{seen.size}"
