cp lib/yard/handlers/ruby/exception_handler.rb /tmp/fix.rb
ruby -W0 -Ilib .k/probe.rb > /tmp/a; LEGACY=1 ruby -W0 -Ilib .k/probe.rb > /tmp/b
paste -d'|' /tmp/a <(sed 's/.* => //' /tmp/b) | sed 's/^/@@P /'
exit 0
