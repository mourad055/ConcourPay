#!/bin/bash
echo "Démarrage de ConcoursPay..."
flutter clean
flutter pub get
flutter run -d chrome
