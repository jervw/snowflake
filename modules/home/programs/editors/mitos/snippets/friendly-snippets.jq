{
  snippet: [
    to_entries[]
    | {name: ($scope + ": " + .key), scope: $scope, body: .value.body}
    + ([.value.prefix] | flatten | map(select(test("\\s") | not)) | if length > 0 then {prefix: .} else {} end)
    + (if .value.description then {description: ([.value.description] | flatten | join(" "))} else {} end)
  ]
}
