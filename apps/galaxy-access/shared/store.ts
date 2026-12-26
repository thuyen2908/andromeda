export interface Store {
  address: string;
  username: string;
  password: string;
  timeZone: string;
}

// The app refuses the sign-in when the browser or device has another one: "Invalid time zone".
export const timeZone = "America/Phoenix";

/** The only place that says which store a test uses. So each worker can get a store of its own later. */
export function testStore(): Store {
  return {
    address: secret("STAGING_WEB_URL"),
    username: secret("STAGING_WEB_USERNAME"),
    password: secret("STAGING_WEB_PASSWORD"),
    timeZone,
  };
}

function secret(name: string): string {
  const value = process.env[name];
  if (!value) throw new Error(`${name} is missing. Start the tests with \`mise run test:web\`.`);
  return value;
}

/** A day in the store, such as "Thursday, December 24, 2026". It can be another day than on this computer. */
export function storeDay(daysFromToday: number, now = new Date()): string {
  const day = new Date(now.getTime() + daysFromToday * 24 * 60 * 60 * 1000);
  return new Intl.DateTimeFormat("en-US", { dateStyle: "full", timeZone }).format(day);
}
