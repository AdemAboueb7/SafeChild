import paho.mqtt.client as mqtt
import numpy as np
import time

BROKER = "localhost"

# Simuler 4s audio bruit blanc (NO_CRY attendu)
audio = (np.random.randn(16000 * 4) * 3000).astype(np.int16)

c = mqtt.Client()
c.connect(BROKER, 1883)
c.loop_start()

print("Envoi", len(audio.tobytes()), "bytes...")
c.publish("baby/audio/raw", audio.tobytes())
time.sleep(4)
c.loop_stop()
print("Fait.")
