const admin = require("firebase-admin");
const {onDocumentCreated} = require("firebase-functions/v2/firestore");
const {logger} = require("firebase-functions");

admin.initializeApp();

async function getTokenForUser(userId) {
  const userDoc = await admin.firestore().collection("users").doc(userId).get();
  const t = userDoc.data()?.fcmToken;
  return typeof t === "string" && t.trim() ? t.trim() : null;
}

/**
 * Cible les destinataires FCM.
 * 1) userId sur l'alerte
 * 2) deviceId -> devices/{id}.userId
 * 3) Sinon : tous les users ayant un fcmToken (démo / mono-famille) si l'alerte a un champ `alert`.
 */
async function collectRecipientTokens(alertData) {
  const directUserId =
    typeof alertData.userId === "string" ? alertData.userId.trim() : "";
  if (directUserId) {
    const token = await getTokenForUser(directUserId);
    return token ? [{token, userId: directUserId}] : [];
  }

  const deviceId =
    typeof alertData.deviceId === "string" ? alertData.deviceId.trim() : "";
  if (deviceId) {
    const deviceSnap = await admin
      .firestore()
      .collection("devices")
      .doc(deviceId)
      .get();
    const uid = deviceSnap.data()?.userId;
    if (typeof uid === "string" && uid.trim()) {
      const u = uid.trim();
      const token = await getTokenForUser(u);
      return token ? [{token, userId: u}] : [];
    }
  }

  const hasAlertCode =
    typeof alertData.alert === "string" && alertData.alert.trim().length > 0;
  if (!hasAlertCode) {
    return [];
  }

  const snap = await admin.firestore().collection("users").get();
  const out = [];
  snap.forEach((doc) => {
    const t = doc.data()?.fcmToken;
    if (typeof t === "string" && t.trim()) {
      out.push({token: t.trim(), userId: doc.id});
    }
  });
  return out.slice(0, 50);
}

function buildNotification(alertData) {
  const code =
    typeof alertData.alert === "string" ? alertData.alert.toUpperCase() : "";
  const temp = typeof alertData.temperature === "number"
    ? alertData.temperature
    : null;
  const hum = typeof alertData.humidite === "number" ? alertData.humidite : null;
  const gaz = typeof alertData.gaz === "number" ? alertData.gaz : null;

  if (typeof alertData.title === "string" && alertData.title.trim()) {
    const title = alertData.title.trim();
    const body =
      typeof alertData.description === "string" && alertData.description.trim()
        ? alertData.description.trim()
        : typeof alertData.details === "string" && alertData.details.trim()
          ? alertData.details.trim()
          : "A new alert has been detected for your baby.";
    return {title, body};
  }

  switch (code) {
    case "ALERT_CRY_HIGH":
      return {
        title: "SafeChild",
        body: "Prolonged crying detected. Check on your baby.",
      };
    case "ALERT_CRY_MILD":
      return {
        title: "SafeChild",
        body: "Crying detected.",
      };
    case "ALERT_GAZ":
      return {
        title: "SafeChild",
        body:
          gaz != null
            ? `Gas sensor reading is high (MQ2: ${gaz}).`
            : "Gas sensor reading is high.",
      };
    case "ALERT_TEMP_FROID":
      return {
        title: "SafeChild",
        body:
          temp != null
            ? `Room temperature dropped to ${temp.toFixed(1)}°C.`
            : "Room temperature is below the safe range.",
      };
    case "ALERT_TEMP_CHAUD":
      return {
        title: "SafeChild",
        body:
          temp != null
            ? `Room temperature reached ${temp.toFixed(1)}°C.`
            : "Room temperature is above the safe range.",
      };
    case "ALERT_HUM_SEC":
      return {
        title: "SafeChild",
        body:
          hum != null
            ? `Humidity dropped to ${hum.toFixed(0)}%.`
            : "Air is drier than recommended.",
      };
    case "ALERT_HUM_HUMIDE":
      return {
        title: "SafeChild",
        body:
          hum != null
            ? `Humidity reached ${hum.toFixed(0)}%.`
            : "Air is more humid than recommended.",
      };
    default:
      return {
        title: "SafeChild",
        body: code ? `Alert: ${code}` : "A new alert has been detected.",
      };
  }
}

exports.sendPushOnAlertCreated = onDocumentCreated("alerts/{alertId}", async (event) => {
  const alertId = event.params.alertId;
  const alertData = event.data?.data();
  if (!alertData) {
    logger.warn("Alert document has no data", {alertId});
    return;
  }

  const targets = await collectRecipientTokens(alertData);
  if (!targets.length) {
    logger.warn("No FCM targets for alert", {alertId});
    return;
  }

  const {title, body} = buildNotification(alertData);

  const android = {
    priority: "high",
    notification: {
      channelId: "safechild_alerts",
      sound: "default",
    },
  };

  const data = {
    alertId: String(alertId),
    route: "alerts",
    type: typeof alertData.type === "string" ? alertData.type : "info",
  };

  if (targets.length === 1) {
    try {
      const response = await admin.messaging().send({
        token: targets[0].token,
        notification: {title, body},
        data,
        android,
      });
      logger.info("Push sent", {alertId, userId: targets[0].userId, response});
    } catch (error) {
      logger.error("Push failed", {alertId, userId: targets[0].userId, error});
    }
    return;
  }

  const tokens = targets.map((t) => t.token);
  try {
    const res = await admin.messaging().sendEachForMulticast({
      tokens,
      notification: {title, body},
      data,
      android,
    });
    logger.info("Multicast push done", {
      alertId,
      success: res.successCount,
      failure: res.failureCount,
    });
  } catch (error) {
    logger.error("Multicast push failed", {alertId, error});
  }
});
