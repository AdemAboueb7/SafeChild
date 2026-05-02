"""
=============================================================
  Baby Cry Detection — PC Gateway
  ESP32 (INMP441)  →  MQTT  →  Ce script  →  MQTT  →  ESP32
=============================================================

Structure de fichiers attendue (même dossier que ce script) :
  gateway.py          ← ce fichier
  cry_detector.h5     ← modèle Keras entraîné
  scaler.pkl          ← StandardScaler sklearn
  threshold.json      ← {"threshold": 0.XX}

Dépendances :
  pip install paho-mqtt numpy librosa scikit-learn tensorflow

Lancement :
  python gateway.py
=============================================================
"""

import paho.mqtt.client as mqtt
import numpy as np
import librosa
import pickle
import json
import time
import sys
import os
import tensorflow as tf

# ─────────────────────────────────────────────────────────────
#  CONFIG  (adapter si besoin)
# ─────────────────────────────────────────────────────────────
BROKER      = "localhost"        # Mosquitto tourne sur ce PC
PORT        = 1883
TOPIC_IN    = "baby/audio/raw"   # ESP32 → gateway
TOPIC_OUT   = "baby/audio/result"# gateway → ESP32  ("CRY" ou "NO_CRY")

# Fréquence d'échantillonnage utilisée sur l'ESP32
ESP32_SR    = 16000
# Fréquence attendue par le modèle (entraîné à 22050 Hz)
MODEL_SR    = 22050

# Paramètres features (doivent correspondre à l'entraînement)
N_MFCC      = 40
MAX_LEN     = 174

# Fichiers modèle (même dossier que ce script)
BASE_DIR    = os.path.dirname(os.path.abspath(__file__))
MODEL_PATH  = os.path.join(BASE_DIR, "cry_detector.h5")
SCALER_PATH = os.path.join(BASE_DIR, "scaler.pkl")
THRESH_PATH = os.path.join(BASE_DIR, "threshold.json")

# ─────────────────────────────────────────────────────────────
#  CHARGEMENT DU MODÈLE
# ─────────────────────────────────────────────────────────────
def load_model():
    for path, label in [(MODEL_PATH, "cry_detector.h5"),
                        (SCALER_PATH, "scaler.pkl"),
                        (THRESH_PATH, "threshold.json")]:
        if not os.path.exists(path):
            print(f"[ERREUR] Fichier manquant : {path}")
            print( "         Placez tous les fichiers dans le même dossier que gateway.py")
            sys.exit(1)

    model     = tf.keras.models.load_model(MODEL_PATH)
    scaler    = pickle.load(open(SCALER_PATH, "rb"))
    threshold = json.load(open(THRESH_PATH))["threshold"]

    print(f"[OK] Modèle chargé          : {MODEL_PATH}")
    print(f"[OK] Scaler chargé          : {SCALER_PATH}")
    print(f"[OK] Seuil de détection     : {threshold:.4f}")
    return model, scaler, threshold

# ─────────────────────────────────────────────────────────────
#  EXTRACTION DE FEATURES (identique à l'entraînement)
# ─────────────────────────────────────────────────────────────
def compute_features(y, sr=MODEL_SR):
    """
    Retourne un tableau (42, 174) = MFCC(40) + delta(40) + rolloff(1)
    ou None si le signal est invalide.
    """
    if len(y) == 0:
        return None

    # Normalisation amplitude
    max_amp = np.max(np.abs(y))
    if max_amp > 0:
        y = y / max_amp

    mfcc    = librosa.feature.mfcc(y=y, sr=sr, n_mfcc=N_MFCC)
    delta   = librosa.feature.delta(mfcc)
    rolloff = librosa.feature.spectral_rolloff(y=y, sr=sr)

    def pad(m):
        if m.shape[1] < MAX_LEN:
            return np.pad(m, ((0, 0), (0, MAX_LEN - m.shape[1])))
        return m[:, :MAX_LEN]

    combined = np.vstack([pad(mfcc), pad(delta), pad(rolloff)])  # (42, 174)
    return combined

# ─────────────────────────────────────────────────────────────
#  PRÉDICTION
# ─────────────────────────────────────────────────────────────
def predict(raw_bytes, model, scaler, threshold):
    """
    raw_bytes : payload MQTT — tableau int16 little-endian envoyé par l'ESP32.
    Retourne (label, prob) où label = "CRY" ou "NO_CRY".
    """
    # 1. Décoder les int16 bruts → float32
    audio = np.frombuffer(raw_bytes, dtype=np.int16).astype(np.float32)
    audio = audio / 32768.0   # normaliser dans [-1.0, 1.0]

    n_samples = len(audio)
    duration  = n_samples / ESP32_SR
    print(f"   Samples reçus : {n_samples}  ({duration:.2f}s à {ESP32_SR} Hz)")

    # 2. Rééchantillonner de 16000 Hz → 22050 Hz (attendu par le modèle)
    if ESP32_SR != MODEL_SR:
        audio = librosa.resample(audio, orig_sr=ESP32_SR, target_sr=MODEL_SR)

    # 3. Extraire les features
    feat = compute_features(audio, sr=MODEL_SR)
    if feat is None:
        print("   [WARN] Features invalides — signal vide ?")
        return "NO_CRY", 0.0

    # 4. Normaliser avec le scaler d'entraînement
    n_feat = feat.shape[0]   # 42
    feat_scaled = scaler.transform(feat.reshape(1, -1)).reshape(1, n_feat, MAX_LEN, 1)

    # 5. Inférence
    prob  = float(model.predict(feat_scaled, verbose=0)[0][0])
    label = "CRY" if prob >= threshold else "NO_CRY"

    return label, prob

# ─────────────────────────────────────────────────────────────
#  CALLBACKS MQTT
# ─────────────────────────────────────────────────────────────
model_ref    = None
scaler_ref   = None
threshold_ref = None
mqtt_client  = None

def on_connect(client, userdata, flags, rc):
    if rc == 0:
        print(f"[MQTT] Connecté au broker  ({BROKER}:{PORT})")
        client.subscribe(TOPIC_IN)
        print(f"[MQTT] Abonné à           : {TOPIC_IN}")
        print( "[MQTT] Publication vers   :", TOPIC_OUT)
        print( "-" * 50)
        print( "En attente d'audio de l'ESP32...")
    else:
        print(f"[MQTT] Échec de connexion  rc={rc}")

def on_disconnect(client, userdata, rc):
    print(f"[MQTT] Déconnecté (rc={rc}) — reconnexion auto...")

def on_message(client, userdata, msg):
    if msg.topic != TOPIC_IN:
        return

    ts = time.strftime("%H:%M:%S")
    print(f"\n[{ts}] Paquet audio reçu — {len(msg.payload)} bytes")

    try:
        label, prob = predict(msg.payload, model_ref, scaler_ref, threshold_ref)
    except Exception as e:
        print(f"   [ERREUR] Prédiction échouée : {e}")
        label, prob = "NO_CRY", 0.0

    bar = "█" * int(prob * 20) + "░" * (20 - int(prob * 20))
    emoji = "🍼 PLEUR DÉTECTÉ !" if label == "CRY" else "✅ Pas de pleur"
    print(f"   [{bar}]  {prob:.1%}   →  {emoji}")

    # Publier le résultat vers l'ESP32
    client.publish(TOPIC_OUT, label)
    print(f"   → Publié '{label}' sur {TOPIC_OUT}")

# ─────────────────────────────────────────────────────────────
#  MAIN
# ─────────────────────────────────────────────────────────────
def main():
    global model_ref, scaler_ref, threshold_ref, mqtt_client

    print("=" * 50)
    print("  Baby Cry Detection — Gateway PC")
    print("=" * 50)

    # Charger le modèle
    model_ref, scaler_ref, threshold_ref = load_model()

    # Connexion MQTT
    client = mqtt.Client(client_id="baby-cry-gateway", clean_session=True)
    client.on_connect    = on_connect
    client.on_disconnect = on_disconnect
    client.on_message    = on_message

    # Taille max du payload MQTT côté broker : 128 KB
    # (doit correspondre à mqtt.setBufferSize(131072) dans l'Arduino)
    client.max_inflight_messages_set(1)

    mqtt_client = client

    try:
        client.connect(BROKER, PORT, keepalive=60)
    except Exception as e:
        print(f"[ERREUR] Impossible de se connecter au broker : {e}")
        print( "         Vérifiez que Mosquitto est lancé sur ce PC.")
        sys.exit(1)

    try:
        client.loop_forever()
    except KeyboardInterrupt:
        print("\nArrêt du gateway.")
        client.disconnect()

if __name__ == "__main__":
    main()
