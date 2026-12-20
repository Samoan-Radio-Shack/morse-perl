package Morse::Player;

# Plays Morse code as a 700 Hz tone at about 20 words a minute. It writes the
# tones to a temporary WAV file and plays it with the system's own player:
# afplay on macOS, PowerShell's SoundPlayer on Windows, and the first of
# paplay, pw-play, aplay, play or ffplay found on Linux and other systems.
# A port of org.tauasa.apps.morse.MorsePlayer.

use strict;
use warnings;

use Exporter 'import';
use File::Spec;
use File::Temp ();
use Morse::Converter ();

our @EXPORT_OK = qw(wav_data player_command play);

use constant {
    SAMPLE_RATE => 44_100,
    FREQUENCY   => 700,
    AMPLITUDE   => 0.5,
    DOT_MS      => 60,
    RAMP_MS     => 10,
};
use constant {
    DASH_MS       => DOT_MS * 3,
    SYMBOL_GAP_MS => DOT_MS,
    LETTER_GAP_MS => DOT_MS * 3,
    WORD_GAP_MS   => DOT_MS * 7,
};

my $PI = 4 * atan2(1, 1);

sub samples { my ($ms) = @_; return int(SAMPLE_RATE * $ms / 1000) }

sub tone {
    my ($ms) = @_;
    my $total = samples($ms);
    my $ramp  = samples(RAMP_MS);
    my @values;
    for my $i (0 .. $total - 1) {
        my $envelope = $i < $ramp          ? $i / $ramp
                     : $i > $total - $ramp ? ($total - $i) / $ramp
                     :                       1;
        my $value = AMPLITUDE * $envelope * sin(2 * $PI * FREQUENCY * $i / SAMPLE_RATE);
        push @values, int($value * 32767);
    }
    return pack 's<*', @values;
}

sub silence { my ($ms) = @_; return "\0\0" x samples($ms) }

# The 16-bit mono PCM samples for a Morse string, without a header.
sub pcm {
    my ($morse) = @_;
    my $pcm = '';
    my @words = split m{ / }, $morse;
    for my $w (0 .. $#words) {
        $pcm .= silence(WORD_GAP_MS) if $w > 0;
        my @letters = split / /, Morse::Converter::trim($words[$w]);
        for my $l (0 .. $#letters) {
            $pcm .= silence(LETTER_GAP_MS) if $l > 0;
            my @symbols = split //, $letters[$l];
            for my $s (0 .. $#symbols) {
                $pcm .= silence(SYMBOL_GAP_MS) if $s > 0;
                $pcm .= tone(DOT_MS)  if $symbols[$s] eq '.';
                $pcm .= tone(DASH_MS) if $symbols[$s] eq '-';
            }
        }
    }
    return $pcm;
}

# A whole WAV file, header and samples, for a Morse string.
sub wav_data {
    my ($morse) = @_;
    my $pcm = pcm($morse);
    return 'RIFF' . pack('V', 36 + length $pcm) . 'WAVE'
         . 'fmt ' . pack('VvvVVvv', 16, 1, 1, SAMPLE_RATE, SAMPLE_RATE * 2, 2, 16)
         . 'data' . pack('V', length $pcm) . $pcm;
}

# The command that plays a WAV file on this system, as a list, or nothing when
# there's no player. $os and $find are for tests: $find says whether a program
# is on the PATH.
sub player_command {
    my ($file, $os, $find) = @_;
    $os   //= $^O;
    $find //= \&on_path;
    if ($os eq 'MSWin32' || $os eq 'cygwin') {
        (my $quoted = $file) =~ s/'/''/g;
        return ('powershell', '-NoProfile', '-NonInteractive', '-Command',
                "(New-Object System.Media.SoundPlayer '$quoted').PlaySync()");
    }
    return ('afplay', $file) if $os eq 'darwin';
    return ('paplay', $file) if $find->('paplay');
    return ('pw-play', $file) if $find->('pw-play');
    return ('aplay', '-q', $file) if $find->('aplay');
    return ('play', '-q', $file) if $find->('play');
    return ('ffplay', '-nodisp', '-autoexit', '-loglevel', 'quiet', $file) if $find->('ffplay');
    return;
}

sub on_path {
    my ($program) = @_;
    for my $dir (File::Spec->path) {
        return 1 if -x File::Spec->catfile($dir, $program);
    }
    return 0;
}

# Plays a Morse string and waits until it ends. Returns false, with a warning
# on STDERR, when there's no player or it fails, as the Java version skips
# --play when there's no audio.
sub play {
    my ($morse) = @_;
    my $tmp = File::Temp->new(SUFFIX => '.wav');
    binmode $tmp;
    print {$tmp} wav_data($morse);
    close $tmp;

    my @command = player_command($tmp->filename);
    if (!@command) {
        warn "Warning: No audio player found (tried paplay, pw-play, aplay, play and ffplay). --play will be skipped.\n";
        return 0;
    }
    my $status = system @command;
    if ($status != 0) {
        warn "Warning: Audio unavailable ($command[0] didn't play the tones). --play will be skipped.\n";
        return 0;
    }
    return 1;
}

1;
