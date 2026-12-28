// The joined report. The same case on two platforms has the same name, so without this Allure takes one for a retry of the other.
const platform = (wanted) => ({
  matcher: ({ labels }) => labels.some(({ name, value }) => name === "platform" && value === wanted),
});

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
  },
};
