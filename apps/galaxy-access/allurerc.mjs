// The joined report. The same case on two platforms has the same name, so without this Allure takes one for a retry of the other.
const platform = (wanted) => ({
  matcher: ({ labels }) => labels.some(({ name, value }) => name === "platform" && value === wanted),
});

/** The first page of the reports. The kinds of charts: https://allurereport.org/docs/v3/configure/#dashboard */
const dashboard = [
  { type: "currentStatus", title: "The newest run" },
  { type: "statusDynamics", title: "Cases in each run" },
  { type: "statusTransitions", title: "New failures and fixes" },
  // Our results name the feature only there.
  { type: "stabilityDistribution", title: "Stability by feature", groupBy: "label-name:subSuite" },
  { type: "durationDynamics", title: "Time of each run" },
  { type: "durations", title: "How long cases take" },
];

export default {
  name: "Galaxy Access",
  // Only the report of a full run gets it. Then it shows how each case did in the runs before.
  historyPath: process.env.ALLURE_HISTORY,
  environments: {
    Web: platform("web"),
    Android: platform("android"),
    "web-ai": { name: "Web, by AI", ...platform("web-ai") },
    "android-ai": { name: "Android, by AI", ...platform("android-ai") },
  },
  plugins: {
    awesome: {
      options: {
        // One file is easy to share. But with all cases, the browser would load up to 1 GB of videos before it shows anything.
        singleFile: !process.env.ALLURE_HISTORY,
        groupBy: ["subSuite"],
      },
    },
    // It compares the runs, so it needs their history.
    ...(process.env.ALLURE_HISTORY && { dashboard: { options: { layout: dashboard } } }),
  },
};
