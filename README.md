# aplication_sunat

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## SUNAT Invoice Mobile

This repository now includes a Flutter mobile client for sending electronic invoices to a SUNAT PHP backend.

### Backend

The PHP endpoint is available at `lib/aplicativoSunatApi/prgs/send_invoice.php` and reuses the existing SUNAT invoice generation and SOAP submission logic.

To run the backend locally from the `lib/aplicativoSunatApi/prgs` directory:

```bash
# Run the PHP built-in server and bind to all interfaces so a physical device can access it
php -S 0.0.0.0:8000 -t lib/aplicativoSunatApi/prgs
```

Notes for emulator vs physical device:
- Android emulator (AVD): use `http://10.0.2.2:8000/send_invoice.php` inside the app.
- Physical Android device on the same Wi-Fi: find your PC IP (e.g., `192.168.1.100`) and use `http://192.168.1.100:8000/send_invoice.php` in the app. Also ensure firewall allows incoming connections to port 8000.
- Alternative (if you cannot open firewall ports): use a tunneling service such as ngrok:

```bash
# from the machine running PHP server
ngrok http 8000
```
Then use the public ngrok URL (https://xxxx.ngrok.io/send_invoice.php) in the app backend URL field.

There is a lightweight ping endpoint to test connectivity at `lib/aplicativoSunatApi/prgs/ping.php`.

### Flutter app

From the repository root:

```bash
flutter pub get
flutter run
```

Open the app and in "Ajustes / Backend" pegue la URL del backend (ej: `http://<PC_IP>:8000/send_invoice.php`) y presione "Probar conexión". Si responde "Conexión OK", puede enviar facturas desde la app.

The app provides a form to enter issuer, customer, invoice, and item data, then sends the invoice to SUNAT through the PHP backend.
