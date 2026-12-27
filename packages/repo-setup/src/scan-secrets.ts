// Stops a commit that holds a readable copy of one of our secrets.
// `fnox scan` fails when a key does not open every value. Then it searches only for those that the key opens,
// because Claude's cloud has a key for the web login alone. A new developer without a key could not commit
// at all, and does not have the values either, so the search is skipped for them. Every other failure stops
// the commit, for example when 1Password was not approved in time.
import { spawnSync } from "node:child_process";

function search(...options: string[]) {
  const scan = spawnSync("fnox", ["scan", "--values", "--staged", ...options], { encoding: "utf8" });
  return { ...scan, output: `${scan.stdout ?? ""}${scan.stderr ?? ""}` };
}

let scan = search();
const opensNotAll = /identity file not found|no matching keys found/i.test(scan.output);
if (opensNotAll) scan = search("--if-missing", "ignore");
const hasNoKey = opensNotAll && /None of the profile's secrets could be resolved/i.test(scan.output);

if (scan.status === 0) {
  // Names the secrets that nobody searched for, because this key does not open them.
  if (opensNotAll) console.log(scan.output);
  console.log("None of the secrets that your key opens is readable in this commit.");
} else if (hasNoKey) {
  console.log("You have no key for the secrets of this repo, so nobody searched for them in this commit.");
} else {
  console.error(scan.output || scan.error?.message);
  console.error(
    "Nothing was committed. Remove the value named above. If 1Password was asking for approval, approve it and try again.",
  );
  process.exitCode = 1;
}
