set -u
H=lib/yard/handlers/ruby/exception_handler.rb
cp $H /tmp/fix.rb; cp .k/main_handler.rb /tmp/main.rb
RL=$(ruby -e 'puts RbConfig::CONFIG["rubylibdir"]'); GD=$(ruby -e 'puts Gem.dir')/gems
for v in main fix; do
  cp /tmp/$v.rb $H
  ruby -W0 -Ilib .k/probe.rb > /tmp/p-$v 2>/tmp/perr-$v
  ruby -W0 -Ilib .k/corpus.rb $PWD/lib > /tmp/y-$v 2>/dev/null
  ruby -W0 -I$PWD/lib .k/corpus.rb $RL > /tmp/s-$v 2>/dev/null
  ruby -W0 -I$PWD/lib .k/corpus.rb $GD > /tmp/g-$v 2>/dev/null
done
LEGACY=1 ruby -W0 -Ilib .k/probe.rb > /tmp/p-legacy
echo "@@PROBE main | fix | legacy"
paste -d'|' /tmp/p-main <(sed 's/.* => //' /tmp/p-fix) <(sed 's/.* => //' /tmp/p-legacy) | sed 's/^/@@P /'
wc -l /tmp/perr-* | sed 's/^/@@ERR /'
for c in y s g; do echo "@@CORPUS $c main=$(wc -l </tmp/$c-main) fix=$(wc -l </tmp/$c-fix)"; diff /tmp/$c-main /tmp/$c-fix | grep '^[<>]' | sed "s/^/@@D$c /"; done
for v in main fix; do
  cp /tmp/$v.rb $H
  for l in "" 1; do
    if [ -n "$l" ]; then export LEGACY=1; else unset LEGACY; fi
    bundle exec rspec --no-color > /tmp/o 2>&1; echo "@@SPEC $v legacy=$l $(grep 'examples,' /tmp/o)"; grep '^rspec ' /tmp/o | sed "s/^/@@F $v legacy=$l /"
  done
done
exit 0
