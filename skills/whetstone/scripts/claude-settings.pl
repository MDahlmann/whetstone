#!/usr/bin/perl
# Adds whetstone's PreToolUse hook to a Claude Code settings file, keeping every
# other setting. Used by init.sh (no jq on many machines; perl and its core JSON::PP
# ship with both Git for Windows and macOS).
#
#   claude-settings.pl check   FILE                     exit 0 if FILE is absent or a JSON object
#   claude-settings.pl install FILE MATCHER COMMAND     prints "installed" or "unchanged"
#
# A hook entry is whetstone's when its command runs whetstone/claude-hook.sh. Install
# removes any such entry (e.g. one with an old path) and adds the wanted one, so
# re-running it never duplicates the entry. The file is rewritten only on a change.
use strict;
use warnings;
use JSON::PP;

my ($mode, $file, $matcher, $command) = @ARGV;
die "usage: claude-settings.pl check FILE | install FILE MATCHER COMMAND\n"
  unless defined $file && ($mode eq 'check' || ($mode eq 'install' && defined $command));

sub load {
  return {} unless -e $file;
  open my $fh, '<:raw', $file or die "whetstone: can't read $file: $!\n";
  local $/;
  my $text = <$fh>;
  close $fh;
  return {} if $text =~ /\A\s*\z/;
  my $data = eval { JSON::PP->new->relaxed->decode($text) };
  die "whetstone: $file is not valid JSON.\n" unless ref $data eq 'HASH';
  return $data;
}

my $settings = load();
exit 0 if $mode eq 'check';

my $ours = qr{whetstone/claude-hook\.sh};
my $hooks = $settings->{hooks} //= {};
die "whetstone: \"hooks\" in $file is not an object.\n" unless ref $hooks eq 'HASH';
my $groups = $hooks->{PreToolUse} //= [];
die "whetstone: \"hooks.PreToolUse\" in $file is not a list.\n" unless ref $groups eq 'ARRAY';

my ($exact, $stale) = (0, 0);
for my $g (@$groups) {
  next unless ref $g eq 'HASH' && ref $g->{hooks} eq 'ARRAY';
  for my $h (@{ $g->{hooks} }) {
    next unless ref $h eq 'HASH' && defined $h->{command} && $h->{command} =~ $ours;
    if (($g->{matcher} // '') eq $matcher && $h->{command} eq $command && @{ $g->{hooks} } == 1) { $exact++ }
    else { $stale++ }
  }
}
if ($exact == 1 && $stale == 0) { print "unchanged\n"; exit 0; }

# Drop every whetstone entry, then any group that is left empty by that.
for my $g (@$groups) {
  next unless ref $g eq 'HASH' && ref $g->{hooks} eq 'ARRAY';
  $g->{hooks} = [ grep { !(ref $_ eq 'HASH' && defined $_->{command} && $_->{command} =~ $ours) } @{ $g->{hooks} } ];
}
@$groups = grep { !(ref $_ eq 'HASH' && ref $_->{hooks} eq 'ARRAY' && !@{ $_->{hooks} }) } @$groups;
push @$groups, {
  matcher => $matcher,
  hooks => [ { type => 'command', command => $command, timeout => 10 } ],
};

my $tmp = "$file.tmp.$$";
open my $out, '>:raw', $tmp or die "whetstone: can't write $tmp: $!\n";
print $out JSON::PP->new->pretty->canonical->indent_length(2)->encode($settings);
close $out or die "whetstone: can't write $tmp: $!\n";
rename $tmp, $file or die "whetstone: can't replace $file: $!\n";
print "installed\n";
