import tensorflow as tf
from tensorflow.keras.preprocessing.image import ImageDataGenerator
import os

# Klasör yolları
BASE_DIR = 'dataset'
TRAIN_DIR = os.path.join(BASE_DIR, 'train')
TEST_DIR = os.path.join(BASE_DIR, 'test')

# Görsel ön işleme
train_datagen = ImageDataGenerator(rescale=1./255, rotation_range=20, horizontal_flip=True, zoom_range=0.1)
test_datagen = ImageDataGenerator(rescale=1./255)

train_generator = train_datagen.flow_from_directory(TRAIN_DIR, target_size=(150, 150), batch_size=16, class_mode='binary')
test_generator = test_datagen.flow_from_directory(TEST_DIR, target_size=(150, 150), batch_size=16, class_mode='binary', shuffle=False)

# Veri dengeleme (Mühendislik hilesi)
class_weight = {0: (1 / 46) * (146 / 2.0), 1: (1 / 100) * (146 / 2.0)}

# Hazır MobileNetV2 Modelini Yükleme
hazir_taban_model = tf.keras.applications.MobileNetV2(input_shape=(150, 150, 3), include_top=False, weights='imagenet')
hazir_taban_model.trainable = False 

# Tiroid Sınıflandırma Katmanları
model = tf.keras.Sequential([
    hazir_taban_model,
    tf.keras.layers.GlobalAveragePooling2D(),
    tf.keras.layers.Dropout(0.5),
    tf.keras.layers.Dense(1, activation='sigmoid')
])

model.compile(optimizer='adam', loss='binary_crossentropy', metrics=['accuracy'])

print("\n[INFO] Yapay Zeka Eğitimi Başlıyor (5 Epoch)...")
model.fit(train_generator, epochs=5, validation_data=test_generator, class_weight=class_weight)

# TFLite formatına çevirme (Telefona gömmek için)
print("\n[INFO] Model TFLite formatına sıkıştırılıyor...")
converter = tf.lite.TFLiteConverter.from_keras_model(model)
tflite_model = converter.convert()

os.makedirs('assets', exist_ok=True)
with open('assets/tiroid_modeli.tflite', 'wb') as f:
    f.write(tflite_model)

print("\n[TEBRİKLER] Yapay zeka beyni üretildi: assets/tiroid_modeli.tflite")