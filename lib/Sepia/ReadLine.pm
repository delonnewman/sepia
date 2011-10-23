package Sepia::ReadLine;
use Term::ReadLine;
use Sepia;
require Exporter;
@ISA='Exporter';
@EXPORT='repl';

sub rl_attempted_complete
{
    my ($text, $line, $start, $end, $mode) = @_;
    my @xs;
    if (substr($line, 0, $start) =~ /^\s*$/ && $text =~ /^,(\S*)$/) {
        my $x = qr/^\Q$1\E/;
        @xs = map ",$_", grep /$x/, keys %Sepia::REPL;
    } else {
        my ($type, $str) = (substr $line, $start && ($start-1), $end) =~ /^([\$\@\%\&]?)(.*)/;
        my %h = qw(@ ARRAY % HASH & CODE * IO $ VARIABLE);
        @xs = Sepia::completions $h{$type||'&'}, $str;
    }
    if ($mode eq 'Perl') {
        return @xs;
    } else {
        $TERM->completion_matches($text,
                                  sub { $_[1] < @xs ? $xs[$_[1]] : () });
    }
}

sub repl
{
    { package main; do $_ for @ARGV }
    $TERM = new Term::ReadLine $0;
    my $rl = Term::ReadLine->ReadLine;
    if ($rl =~ /Gnu/) {
        my $attr = $TERM->Attribs;
        $attr->{attempted_completion_function} = \&rl_attempted_complete;
    } elsif ($rl =~ /Perl/) {
        $readline::rl_completion_function = sub {
            rl_attempted_complete(@_, $_[2] + length($_[0]), 'Perl');
        };
        $readline::var_TcshCompleteMode = 1;
    # XXX: probably helpful...
    # } elsif (grep -x "$_/rlwrap", split ':', $ENV{PATH}) {
    #     warn "Sepia::ReadLine: Falling back to rlwrap.\n";
    } else {
        warn "Sepia::ReadLine: No completion with $rl.\n";
    }
    $Sepia::READLINE = sub { $TERM->readline(Sepia::prompt()) };
    goto &Sepia::repl;
}

1;
