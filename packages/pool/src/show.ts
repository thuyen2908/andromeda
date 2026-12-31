// Prints who and what is lent right now. `mise run pool:show` starts it.
import { PoolClient } from "./client.ts";

const [environment, store] = process.argv.slice(2);
if (!environment || !store) throw new Error("Say which pool, such as: staging 'PINK TESTING NATIVE'");
console.table(await new PoolClient(environment, store).show());
