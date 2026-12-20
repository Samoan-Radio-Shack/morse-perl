use strict;
use warnings;
use utf8;
use Test::More;
use File::Spec;
use File::Temp ();
use FindBin;

my $morse = File::Spec->catfile($FindBin::Bin, '..', 'bin', 'morse');

# Runs bin/morse with these arguments, and returns its exit code, output and errors.
sub run {
    my @args = @_;
    my ($out, $err) = (File::Temp->new, File::Temp->new);
    open my $saved_out, '>&', \*STDOUT or die $!;
    open my $saved_err, '>&', \*STDERR or die $!;
    open STDOUT, '>', $out->filename or die $!;
    open STDERR, '>', $err->filename or die $!;
    system $^X, $morse, @args;
    my $code = $? >> 8;
    open STDOUT, '>&', $saved_out or die $!;
    open STDERR, '>&', $saved_err or die $!;
    return ($code, slurp($out->filename), slurp($err->filename));
}

sub slurp {
    open my $fh, '<:encoding(UTF-8)', $_[0] or die $!;
    local $/;
    my $text = <$fh>;
    $text =~ s/\r\n/\n/g;
    return $text;
}

my ($code, $out, $err) = run('encode', 'Hello', 'World');
is $code, 0, 'encode succeeds';
is $out, <<'OUT', 'and prints the Java version\'s box, the words joined';
┌─ Input (Text) ────────────────────────────────────────
│  Hello World
├─ Output (Morse) ──────────────────────────────────────
│  .... . .-.. .-.. --- / .-- --- .-. .-.. -..
└────────────────────────────────────────────────────────
OUT
is $err, '', 'with nothing on stderr';

($code, $out) = run('DECODE', '-- --- .-. ... .');
is $code, 0, 'the command is not case-sensitive';
is $out, <<'OUT', 'decode prints the text';
┌─ Input (Morse) ───────────────────────────────────────
│  -- --- .-. ... .
├─ Output (Text) ───────────────────────────────────────
│  MORSE
└────────────────────────────────────────────────────────
OUT

($code, $out, $err) = run('decode', '..---.');
is $code, 1, 'an unknown code fails';
is $out, '', 'printing nothing';
is $err, "ERROR: Unknown Morse sequence: '..---.'.\n", 'and naming the code';

SKIP: {
    skip 'arguments reach Perl in the console code page on Windows', 2 if $^O eq 'MSWin32';
    ($code, $out, $err) = run('encode', 'ñ');
    is $code, 1, 'a character with no code fails';
    is $err, "ERROR: Unsupported character: 'Ñ' (position 1 in word \"Ñ\").\n", 'naming it, read as UTF-8';
}

($code, $out, $err) = run();
is $code, 1, 'no command fails';
is $err, "ERROR: No command specified.\n", 'saying so';
is $out, "Run with --help for usage information.\n", 'and pointing at --help';

($code, $out, $err) = run('translate', 'x');
is $code, 1, 'an unknown command fails';
is $err, "ERROR: Unknown command: 'translate'. Expected 'encode' or 'decode'.\n", 'naming the two there are';

($code, $out, $err) = run('gui');
is $code, 1, 'gui fails';
is $err, "ERROR: morse-perl has no GUI. Use 'encode' or 'decode'.\n", 'saying there is no GUI';

($code, $out, $err) = run('encode', '--play');
is $code, 1, 'no input fails';
is $err, "ERROR: No input provided.\n", 'saying so';

for my $args (['--help'], ['-h'], ['encode', '--help', 'x']) {
    ($code, $out) = run(@$args);
    is $code, 0, "@$args succeeds";
    like $out, qr/^USAGE:\n  morse <command> \[options\] <input>$/m, 'and prints the help';
}

done_testing;
