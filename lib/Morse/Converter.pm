package Morse::Converter;

# Converts text to Morse code and back. Letters are separated by one space,
# words by " / ". A port of org.tauasa.apps.morse.MorseConverter.

use strict;
use warnings;

use Exporter 'import';
our @EXPORT_OK = qw(encode decode encode_map);
our $VERSION   = '1.0.0';

my %ENCODE = (
    # Letters
    A => '.-',    B => '-...',  C => '-.-.',  D => '-..',
    E => '.',     F => '..-.',  G => '--.',   H => '....',
    I => '..',    J => '.---',  K => '-.-',   L => '.-..',
    M => '--',    N => '-.',    O => '---',   P => '.--.',
    Q => '--.-',  R => '.-.',   S => '...',   T => '-',
    U => '..-',   V => '...-',  W => '.--',   X => '-..-',
    Y => '-.--',  Z => '--..',
    # Digits
    0 => '-----', 1 => '.----', 2 => '..---', 3 => '...--',
    4 => '....-', 5 => '.....', 6 => '-....', 7 => '--...',
    8 => '---..', 9 => '----.',
    # Punctuation
    '.' => '.-.-.-', ',' => '--..--', '?' => '..--..',
    '!' => '-.-.--', '-' => '-....-', '/' => '-..-.',
    '@' => '.--.-.', '(' => '-.--.',  ')' => '-.--.-',
);
my %DECODE = reverse %ENCODE;

# Encodes plain text. Case doesn't matter, and any run of whitespace is one
# word break. Dies with a message for empty input or a character with no code.
sub encode {
    my ($text) = @_;
    die "Input text must not be empty.\n" if !defined $text || $text !~ /\S/;

    my @words = split /\s+/, uc trim($text);
    my @out;
    for my $word (@words) {
        my @codes;
        my $position = 0;
        for my $ch (split //, $word) {
            $position++;
            my $code = $ENCODE{$ch};
            die "Unsupported character: '$ch' (position $position in word \"$word\").\n" if !defined $code;
            push @codes, $code;
        }
        push @out, join ' ', @codes;
    }
    return join ' / ', @out;
}

# Decodes Morse code: '.' and '-', one space between letters, " / " between
# words. Extra spaces are ignored. Dies with a message for empty input or a
# sequence with no letter.
sub decode {
    my ($morse) = @_;
    die "Input Morse code must not be empty.\n" if !defined $morse || $morse !~ /\S/;

    (my $normalised = trim($morse)) =~ s/ {2,}/ /g;
    my @out;
    for my $word (split m{ / }, $normalised) {
        my $text = '';
        for my $code (split / /, trim($word)) {
            next if $code eq '';
            my $ch = $DECODE{$code};
            die "Unknown Morse sequence: '$code'.\n" if !defined $ch;
            $text .= $ch;
        }
        push @out, $text;
    }
    return join ' ', @out;
}

# A copy of the table, character to code.
sub encode_map { return {%ENCODE} }

sub trim {
    my ($s) = @_;
    $s =~ s/^\s+|\s+$//g;
    return $s;
}

1;
