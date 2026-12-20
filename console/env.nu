# env.nu
#
# Installed by:
# version = "0.116.2"
#
# Previously, environment variables were typically configured in `env.nu`.
# In general, most configuration can and should be performed in `config.nu`
# or one of the autoload directories.
#
# This file is generated for backwards compatibility for now.
# It is loaded before config.nu and login.nu
#
# See https://www.nushell.sh/book/configuration.html
#
# Also see `help config env` for more options.
#
# You can remove these comments if you want or leave
# them for future reference.

let data_home = ($env.XDG_DATA_HOME? | default ($env.HOME | path join ".local/share"))
let local_bin = ($env.HOME | path join ".local/bin")
let subnet_pm_bin = ($data_home | path join "state/prefix/subnet-pm/current/bin")
let runpm_bin = ($data_home | path join "state/prefix/runpm/current/bin")
$env.PATH = ($env.PATH | prepend $local_bin | prepend $subnet_pm_bin | prepend $runpm_bin | uniq)

