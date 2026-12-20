use 5.016;
use strict;
use warnings;
use ExtUtils::MakeMaker;

WriteMakefile(
    NAME             => 'Morse::Converter',
    DISTNAME         => 'morse-perl',
    VERSION_FROM     => 'lib/Morse/Converter.pm',
    ABSTRACT         => 'Converts text to Morse code and back, and plays it as tones',
    AUTHOR           => 'Tauasa Timoteo',
    LICENSE          => 'mit',
    MIN_PERL_VERSION => '5.016',
    EXE_FILES        => ['bin/morse'],
    PREREQ_PM        => {},
    TEST_REQUIRES    => { 'Test::More' => '0.88' },
    test             => { TESTS => 't/*.t' },
);
