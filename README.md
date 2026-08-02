# Aplicación SUNAT

Aplicación desarrollada en **Flutter** para la emisión y envío de comprobantes electrónicos (facturas) a la **SUNAT**, utilizando un backend desarrollado en **PHP**.

## Descripción

Este proyecto permite generar y enviar comprobantes electrónicos desde una aplicación móvil hacia un servidor PHP, el cual se encarga de:

- Generar el archivo XML de la factura.
- Firmar digitalmente el comprobante.
- Enviar la factura electrónica a la SUNAT mediante el servicio SOAP.
- Procesar y devolver la respuesta del envío.

## Requisitos

Antes de ejecutar el proyecto, asegúrese de tener instalado:

- Flutter SDK
- Dart SDK
- PHP 8 o superior
- Un navegador o dispositivo Android
- Android Studio o Visual Studio Code (opcional)

## Instalación

Desde la carpeta principal del proyecto ejecute:

```bash
flutter pub get
```

Luego inicie la aplicación:

```bash
flutter run
```

---

# Backend PHP

El servicio encargado de comunicarse con SUNAT se encuentra en:

```
lib/aplicativoSunatApi/prgs/send_invoice.php
```

Este archivo reutiliza toda la lógica existente del proyecto para:

- Generar XML
- Firmar el comprobante
- Enviar el documento a SUNAT
- Obtener la respuesta del servicio

## Ejecutar el servidor PHP

Ubíquese en la carpeta del proyecto y ejecute:

```bash
php -S 0.0.0.0:8000 -t lib/aplicativoSunatApi/prgs
```

Con ello el servidor quedará disponible en el puerto **8000**.

---

# Configuración de la conexión

## Emulador Android

Si utiliza el emulador oficial de Android Studio (AVD), configure la URL:

```
http://10.0.2.2:8000/send_invoice.php
```

---

## Dispositivo Android físico

Si utiliza un teléfono conectado a la misma red Wi-Fi que su computadora:

1. Obtenga la dirección IP de su computadora.

Ejemplo:

```
192.168.1.100
```

2. Configure la siguiente URL dentro de la aplicación:

```
http://192.168.1.100:8000/send_invoice.php
```

> Reemplace la dirección IP por la correspondiente a su equipo.

Además, verifique que el Firewall de Windows permita conexiones entrantes al puerto **8000**.

---

## Utilizar Ngrok (opcional)

Si no puede abrir el puerto del firewall o desea probar desde otra red, puede utilizar **Ngrok**.

Ejecute:

```bash
ngrok http 8000
```

Ngrok generará una dirección pública similar a:

```
https://xxxxxxxx.ngrok.io
```

La URL del backend será:

```
https://xxxxxxxx.ngrok.io/send_invoice.php
```

---

# Prueba de conexión

El proyecto incluye un servicio de prueba para verificar que el servidor esté funcionando correctamente.

Archivo:

```
lib/aplicativoSunatApi/prgs/ping.php
```

Puede acceder desde el navegador:

```
http://<IP_PC>:8000/ping.php
```

Si todo funciona correctamente obtendrá una respuesta similar a:

```json
{
  "ok": true,
  "message": "ping ok"
}
```

---

# Configuración de la aplicación

Abra la aplicación móvil y diríjase a:

```
Ajustes → Backend
```

Ingrese la dirección del servidor, por ejemplo:

```
http://192.168.1.100:8000/send_invoice.php
```

Posteriormente presione:

```
Probar conexión
```

Si todo está correctamente configurado aparecerá el mensaje:

```
Conexión OK
```

---

# Funcionalidades

La aplicación permite:

- Registrar los datos del emisor.
- Registrar los datos del cliente.
- Agregar productos o servicios.
- Calcular automáticamente los importes.
- Generar facturas electrónicas.
- Enviar comprobantes electrónicos a SUNAT.
- Visualizar la respuesta del servidor.
- Verificar la conexión con el backend.

---

# Estructura principal del proyecto

```
lib/
│
├── aplicativoSunatApi/
│   ├── api/
│   ├── cdr/
│   ├── certificados/
│   ├── docs/
│   ├── prgs/
│   │     ├── ping.php
│   │     └── send_invoice.php
│   └── xml/
│
├── main.dart
└── ...
```

---

# Tecnologías utilizadas

- Flutter
- Dart
- PHP
- SOAP
- XML
- SUNAT API
- Material Design

---

# Autor

Proyecto desarrollado como aplicación móvil para el envío de comprobantes electrónicos a la SUNAT utilizando Flutter y PHP.
