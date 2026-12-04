#!/usr/bin/perl
use strict;
use warnings;

die "Usage: $0 METHOD\n" unless @ARGV;
my $method = $ARGV[0];

my %mon = (Jan=>1, Feb=>2, Mar=>3, Apr=>4, May=>5, Jun=>6,
           Jul=>7, Aug=>8, Sep=>9, Oct=>10, Nov=>11, Dec=>12);

open(my $fh, '<', 'access_log') or die "Cannot open access_log: $!\n";
my @entries;
my $n = 0;
while (my $line = <$fh>) {
    chomp $line;
    my ($ip, $time, $req, $status, $bytes) =
        $line =~ /^(\S+) \S+ \S+ \[([^\]]+)\] "([^"]*)" (\S+) (\S+)/;
    next unless defined $ip;
    next if $req eq '-';
    my ($m, $path) = split(' ', $req);
    next unless defined $path && $m eq $method;
    $bytes = 0 if $bytes eq '-';
    my ($date, $hms) = $time =~ m{^(\d+/\w+/\d+):(\d+:\d+:\d+)};
    push @entries, { line => $line, ip => $ip, path => $path, status => $status,
                     bytes => $bytes, date => $date, hms => $hms, n => $n++ };
}
close($fh);

my @sorted = sort {
    $a->{status} <=> $b->{status}
 || $b->{bytes}  <=> $a->{bytes}
 || $a->{path}   cmp $b->{path}
} @entries;

open(my $out, '>', 'result.txt') or die "Cannot open result.txt: $!\n";
print $out "$_->{line}\n" for @sorted;
close($out);

my (%paths, %client_bytes);
for my $e (@entries) {
    $paths{$e->{path}} = 1;
    $client_bytes{$e->{ip}} += $e->{bytes};
}
print "Different request paths: " . scalar(keys %paths) . "\n";
my ($top) = sort { $client_bytes{$b} <=> $client_bytes{$a} || $a cmp $b } keys %client_bytes;
if (defined $top) {
    print "Client with most bytes: $top ($client_bytes{$top} bytes)\n";
} else {
    print "No entries with method $method\n";
}

my (%days, %clients);
for my $e (@entries) {
    push @{ $days{$e->{date}} }, $e;
    $clients{$e->{date}}{$e->{ip}} = 1;
}

sub date_key {
    my ($d, $m, $y) = split('/', $_[0]);
    return sprintf("%04d%02d%02d", $y, $mon{$m}, $d);
}

open(my $byd, '>', 'by_days.txt') or die "Cannot open by_days.txt: $!\n";
for my $day (sort { @{ $days{$b} } <=> @{ $days{$a} } || date_key($a) cmp date_key($b) } keys %days) {
    print $byd "$day:\n";
    print $byd "Different clients: " . scalar(keys %{ $clients{$day} }) . "\n";
    for my $e (sort { $a->{hms} cmp $b->{hms} || $a->{n} <=> $b->{n} } @{ $days{$day} }) {
        print $byd "$e->{line}\n";
    }
    print $byd "\n";
}
close($byd);
