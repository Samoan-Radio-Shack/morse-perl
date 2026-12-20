use strict;
use warnings;
use Test::More;
use Morse::Converter qw(encode decode encode_map);

# The cases from the Java version's MorseConverterTest, then a few more.
is encode('A'), '.-', 'a single letter';
is encode('SOS'), '... --- ...', 'a word';
is encode('HI THERE'), '.... .. / - .... . .-. .', 'words are split by " / "';
is encode('a'), '.-', 'lower case is the same as upper';
is encode('123'), '.---- ..--- ...--', 'digits';
is encode('.'), '.-.-.-', 'punctuation';
like eval { encode('Hello #World'); 1 } ? '' : $@, qr/^Unsupported character: '#' \(position 1 in word "#WORLD"\)\.$/,
    'an unsupported character is refused, naming where it is';
like eval { encode('   '); 1 } ? '' : $@, qr/^Input text must not be empty\./, 'blank text is refused';

is decode('.-'), 'A', 'a single code';
is decode('... --- ...'), 'SOS', 'a word in Morse';
is decode('.... .. / - .... . .-. .'), 'HI THERE', 'words in Morse';
is decode('.---- ..--- ...--'), '123', 'digits in Morse';
like eval { decode('..---.'); 1 } ? '' : $@, qr/^Unknown Morse sequence: '\.\.---\.'\.$/, 'an unknown code is refused';
like eval { decode(''); 1 } ? '' : $@, qr/^Input Morse code must not be empty\./, 'empty Morse is refused';

is decode(encode('HELLO WORLD')), 'HELLO WORLD', 'a round trip';
is decode(encode('MEETING AT 3PM')), 'MEETING AT 3PM', 'a round trip with digits';

is encode("  two\t\n words  "), '- .-- --- / .-- --- .-. -.. ...', 'any whitespace between words is one break';
is decode('  ...   ---   ...  /  ..  '), 'SOS I', 'extra spaces in Morse are ignored';

my $map = encode_map();
is scalar(keys %$map), 45, 'all 45 characters have a code';
my %codes;
$codes{$_}++ for values %$map;
is scalar(keys %codes), 45, 'no two characters share a code';
for my $ch (sort keys %$map) {
    is decode($map->{$ch}), $ch, "$ch round-trips";
}
$map->{A} = 'changed';
is encode('A'), '.-', 'changing the copy leaves the table alone';

done_testing;
