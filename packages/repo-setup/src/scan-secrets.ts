// Stops a commit that holds a readable copy of one of our secrets.
// `fnox scan` fails without a key, and then a new developer could not commit at all. Someone without a key
// does not have the values either, so the search is skipped for them. Every other failure stops the commit,
// for example when 1Password was not approved in time.
import { spawnSync } from "node:child_process";

const scan = spawnSync("fnox", ["scan", "--values", "--staged"], { encoding: "utf8" });
const output = `${scan.stdout ?? ""}${scan.stderr ?? ""}`;
const hasNoKey = /identity file not found|no matching keys found/i.test(output);

if (scan.status === 0) {
  console.log("None of our secrets is readable in this commit.");
} else if (hasNoKey) {
  console.log("You have no key for the secrets of this repo, so nobody searched for them in this commit.");
} else {
  console.error(output || scan.error?.message);
  console.error(
    "Nothing was committed. Remove the value named above. If 1Password was asking for approval, approve it and try again.",
  );
  process.exitCode = 1;
}
