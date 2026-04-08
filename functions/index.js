/**
 * Cloud Function — Alerte Slack sur new fatal issue Crashlytics
 *
 * Trigger : onNewFatalIssuePublished (Firebase Alerts v2)
 * Action  : Post un message dans #datawatch via Slack Bot
 */

const { onNewFatalIssuePublished } = require("firebase-functions/v2/alerts/crashlytics");
const { WebClient } = require("@slack/web-api");

// Channel #datawatch
const SLACK_CHANNEL = "YOUR_SLACK_CHANNEL_ID"; // ex: C066SPKDW1M

// Token stocké en secret Firebase (recommandé)
// Fallback : variable d'environnement
const getSlackClient = () => {
  const token = process.env.SLACK_TOKEN;
  if (!token) {
    throw new Error("SLACK_TOKEN non configuré. Exécute : firebase functions:secrets:set SLACK_TOKEN");
  }
  return new WebClient(token);
};

exports.notifyNewCrash = onNewFatalIssuePublished(
  { secrets: ["SLACK_TOKEN"] },
  async (event) => {
    const issue = event.data;
    const slack = getSlackClient();

    const message =
      `🚨 *New Fatal Issue — Crashlytics*\n\n` +
      `*Title:* ${issue.title}\n` +
      `*Subtitle:* ${issue.subtitle}\n` +
      `*App:* ${issue.appInfo.appName} v${issue.appInfo.appVersion} (build ${issue.appInfo.buildVersion})\n` +
      `*Platform:* ${issue.appInfo.platform}\n` +
      `*ID:* ${issue.id}\n\n` +
      `<${issue.issueUri}|🔍 Voir dans la console Firebase>`;

    await slack.chat.postMessage({
      channel: SLACK_CHANNEL,
      text: message,
      unfurl_links: false,
    });

    console.log(`✅ Alerte Slack envoyée pour issue: ${issue.id}`);
  }
);
