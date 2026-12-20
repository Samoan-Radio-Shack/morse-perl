use strict;
use warnings;
use Test::More;
use Morse::Player qw(wav_data player_command);

# 44.1 kHz, 16-bit mono: 2 bytes a sample, 88.2 bytes a millisecond.
my $bytes_per_ms = 44_100 * 2 / 1000;

sub data_length {
    my ($wav) = @_;
    is substr($wav, 0, 4), 'RIFF', 'a RIFF file';
    is substr($wav, 8, 8), 'WAVEfmt ', 'a WAVE with a format chunk';
    my ($fmt_size, $format, $channels, $rate, $byte_rate, $align, $bits) = unpack 'VvvVVvv', substr($wav, 16, 20);
    is_deeply [$fmt_size, $format, $channels, $rate, $byte_rate, $align, $bits], [16, 1, 1, 44_100, 88_200, 2, 16], '16-bit mono PCM at 44.1 kHz';
    is substr($wav, 36, 4), 'data', 'then the samples';
    my $length = unpack 'V', substr($wav, 40, 4);
    is length($wav), 44 + $length, 'the data chunk says how long it is';
    is unpack('V', substr($wav, 4, 4)), 36 + $length, 'and so does the RIFF header';
    return $length;
}

is data_length(wav_data('.')), 60 * $bytes_per_ms, 'a dot is 60 ms';
is data_length(wav_data('-')), 180 * $bytes_per_ms, 'a dash is 180 ms';
is data_length(wav_data('..')), (60 + 60 + 60) * $bytes_per_ms, 'symbols in a letter are 60 ms apart';
is data_length(wav_data('. .')), (60 + 180 + 60) * $bytes_per_ms, 'letters are 180 ms apart';
is data_length(wav_data('. / .')), (60 + 420 + 60) * $bytes_per_ms, 'words are 420 ms apart';

my @dot = unpack 's<*', substr(wav_data('.'), 44);
is $dot[0], 0, 'a tone starts silent, so it does not click';
my ($max) = sort { $b <=> $a } map { abs } @dot;
cmp_ok $max, '>', 16_000, 'and reaches about half of full scale';
cmp_ok $max, '<=', 16_384, 'and no more';
my @gap = unpack 's<*', substr(wav_data('. .'), 44 + 60 * $bytes_per_ms, 180 * $bytes_per_ms);
is_deeply [grep { $_ != 0 } @gap], [], 'a gap is silent';

my $none = sub { 0 };
my %has = (aplay => 1, ffplay => 1);
is_deeply [player_command('x.wav', 'darwin', $none)], ['afplay', 'x.wav'], 'macOS plays with afplay';
is_deeply [player_command("C:\\it's.wav", 'MSWin32', $none)],
    ['powershell', '-NoProfile', '-NonInteractive', '-Command', "(New-Object System.Media.SoundPlayer 'C:\\it''s.wav').PlaySync()"],
    'Windows plays with PowerShell, the path quoted';
is_deeply [player_command('x.wav', 'linux', sub { $has{$_[0]} })], ['aplay', '-q', 'x.wav'], 'Linux plays with the first player it finds';
is_deeply [player_command('x.wav', 'linux', $none)], [], 'and with none, there is no command';

done_testing;
