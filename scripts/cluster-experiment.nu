def main [gate: string] {
    mkdir .local/101
    let log = $".local/101/($gate).log"
    let result = if $gate == "build" {
        do { ^/usr/bin/swift build -c debug -Xswiftc -warnings-as-errors --product cluster } | complete
    } else if $gate == "test" {
        do { ^/usr/bin/swift test -c debug -Xswiftc -warnings-as-errors --filter ClusterPluginTests } | complete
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
