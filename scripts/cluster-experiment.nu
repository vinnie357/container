def main [gate: string] {
    # Swift plugin caches persist the build environment.
    let swift_env = [
        $"HOME=($env.HOME)"
        $"PATH=($env.PATH | str join ':')"
        $"TMPDIR=($env.TMPDIR? | default '/tmp')"
    ] | append (if ($env.DEVELOPER_DIR? | is-not-empty) { [$"DEVELOPER_DIR=($env.DEVELOPER_DIR)"] } else { [] })
    mkdir .local/101
    let log = $".local/101/($gate).log"
    let result = if $gate == "build" {
        do { ^/usr/bin/env -i ...$swift_env /usr/bin/swift build -c debug -Xswiftc -warnings-as-errors --product cluster } | complete
    } else if $gate == "test" {
        do { ^/usr/bin/env -i ...$swift_env /usr/bin/swift test -c debug -Xswiftc -warnings-as-errors --filter ClusterPluginTests } | complete
    } else {
        error make {msg: $"Unknown gate: ($gate)"}
    }
    ($result.stdout + $result.stderr) | save --force $log
    if $result.exit_code != 0 {
        print $"FAIL ($gate): ($log)"
        print (($result.stdout + $result.stderr) | lines | where {|line| $line =~ 'error:|failed|fatal:' } | first 1 | str join "\n")
        exit $result.exit_code
    }
    print $"PASS ($gate): ($log)"
}
