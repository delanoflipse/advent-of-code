#!/usr/bin/env perl
use v5.36;
use Time::HiRes qw(time);
use List::Util  qw(sum0);

my $file = shift // 'input.txt';
open my $fh, '<', $file or die "Cannot open $file: $!";
chomp(my @lines = <$fh>);
close $fh;

sub covers ($sub, $line_chars) {
    my @sub_chars  = split //, $sub;
    my $sub_len    = @sub_chars;

    # From the first character after sub to end of the line
    for my $idx ($sub_len .. $#$line_chars) {
        my $sub_idx   = $idx % $sub_len;
        my $sub_char  = $sub_chars[$sub_idx];
        my $line_char = $line_chars->[$idx];

        if ($sub_char eq '?') {
            $sub_chars[$sub_idx] = $line_char if $line_char ne '?';
        }
        elsif ($line_char ne '?' and $sub_char ne $line_char) {
            return 0;
        }
    }

    return 1;
}

sub shortest_sequence_length ($line) {
    my @line_chars = split //, $line;

    for my $len (1 .. @line_chars) {
        my $sub = substr($line, 0, $len);
        return $len if covers($sub, \@line_chars);
    }

    return scalar @line_chars;
}

sub part1 (@lines) {
    return sum0 map { shortest_sequence_length($_) } @lines;
}

sub part2 (@lines) {
    return shortest_sequence_length(join '', @lines);
}

my $start  = time;
my $result = part1(@lines);
printf "Solution 1: %s (%.2f ms)\n", $result, (time - $start) * 1e3;

$start  = time;
$result = part2(@lines);
printf "Solution 2: %s (%.2f ms)\n", $result, (time - $start) * 1e3;