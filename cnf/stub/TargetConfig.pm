package TargetConfig;

use Config;

$^O = $Config{osname} if $Config{osname};

1;
