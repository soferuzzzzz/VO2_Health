# 🚀 VO2 Health - App Store Setup Guide

## 📋 Forberedelser før App Store Connect

### ✅ Hva som allerede er klart:
- [x] Privacy Policy (PrivacyPolicy.html)
- [x] Terms of Service (TermsOfService.html)  
- [x] Data Collection Declaration (DataCollectionDeclaration.html)
- [x] Launch Screen (LaunchScreen.storyboard)
- [x] App Icon SVG (AppIcon.svg)
- [x] App kompilerer uten feil
- [x] Alle nødvendige modeller og views

### ❌ Hva som må gjøres:

## 1. 🎨 App Icon & Assets

### 1.1 Konverter SVG til PNG
```bash
# Installer ImageMagick hvis du ikke har det
brew install imagemagick

# Konverter SVG til 1024x1024 PNG
convert AppIcon.svg -resize 1024x1024 AppIcon_1024x1024.png
```

### 1.2 Generer alle ikonstørrelser
```bash
# 20x20 (iPhone)
convert AppIcon_1024x1024.png -resize 40x40 Icon_20x20@2x.png
convert AppIcon_1024x1024.png -resize 60x60 Icon_20x20@3x.png

# 29x29 (iPhone)
convert AppIcon_1024x1024.png -resize 58x58 Icon_29x29@2x.png
convert AppIcon_1024x1024.png -resize 87x87 Icon_29x29@3x.png

# 40x40 (iPhone)
convert AppIcon_1024x1024.png -resize 80x80 Icon_40x40@2x.png
convert AppIcon_1024x1024.png -resize 120x120 Icon_40x40@3x.png

# 60x60 (iPhone)
convert AppIcon_1024x1024.png -resize 120x120 Icon_60x60@2x.png
convert AppIcon_1024x1024.png -resize 180x180 Icon_60x60@3x.png

# 76x76 (iPad)
convert AppIcon_1024x1024.png -resize 152x152 Icon_76x76@2x.png

# 83.5x83.5 (iPad Pro)
convert AppIcon_1024x1024.png -resize 167x167 Icon_83.5x83.5@2x.png
```

### 1.3 Plasser ikonene i Xcode
1. Åpne `Assets.xcassets` i Xcode
2. Dra og slipp hvert PNG-ikon til riktig plass i AppIcon.appiconset
3. Sjekk at alle ikoner er plassert riktig

## 2. 🌐 Host Privacy Policy & Terms

### 2.1 Opprett nettside
```html
<!-- Opprett en enkel nettside med følgende sider: -->
- privacy-policy.html
- terms-of-service.html  
- data-collection.html
```

### 2.2 Host på nettside
```bash
# Eksempel på hosting:
- GitHub Pages (gratis)
- Netlify (gratis)
- Din egen nettside
- Firebase Hosting
```

### 2.3 URL-struktur
```
https://vo2connect.no/privacy-policy
https://vo2connect.no/terms-of-service
https://vo2connect.no/data-collection
```

## 3. 📱 Screenshots

### 3.1 Nødvendige enheter
- iPhone 15 Pro (1290 x 2796)
- iPhone 15 Plus (1290 x 2796)
- iPhone 15 (1179 x 2556)
- iPhone SE (750 x 1334)
- iPad Pro 12.9" (2048 x 2732)
- iPad Pro 11" (1668 x 2388)

### 3.2 Screenshot-innhold
1. **Hjemmeside** - Viser VO2 Max og dagens tips
2. **Test-side** - Viser 6-minutters test
3. **Toppliste** - Viser leaderboards
4. **Profil** - Viser linjegraf og statistikk
5. **Innstillinger** - Viser app-innstillinger

### 3.3 Screenshot-tips
- Bruk ekte data (ikke placeholder)
- Vis appen i beste lys
- Inkluder norske tekster
- Vis alle hovedfunksjoner

## 4. 🔐 Code Signing & Provisioning

### 4.1 Distribution Certificate
```bash
# I Xcode:
1. Xcode > Preferences > Accounts
2. Velg Apple ID
3. Manage Certificates
4. + > Apple Distribution
```

### 4.2 Provisioning Profile
```bash
# I Xcode:
1. Project Settings > Signing & Capabilities
2. Velg "Automatically manage signing"
3. Velg Team (din Apple Developer account)
4. Bundle Identifier: no.vo2connect.VO2-Health
```

### 4.3 Bundle Identifier
```swift
// Sjekk at Bundle ID er riktig i:
// Project Settings > General > Bundle Identifier
no.vo2connect.VO2-Health
```

## 5. 📋 App Store Connect Setup

### 5.1 Opprett ny app
1. Gå til [App Store Connect](https://appstoreconnect.apple.com)
2. My Apps > + > New App
3. Fyll ut:
   - **Platforms:** iOS
   - **Name:** VO2 Health
   - **Primary language:** Norwegian (Bokmål)
   - **Bundle ID:** no.vo2connect.VO2-Health
   - **SKU:** vo2health2024
   - **User Access:** Full Access

### 5.2 App Information
```yaml
App Name: VO2 Health
Subtitle: Mål din kondisjon, utfordre deg selv
Category: Health & Fitness
Subcategory: Sports
Content Rights: You own or have licensed all rights to your app
Age Rating: 4+ (No objectionable content)
```

### 5.3 Pricing & Availability
```yaml
Price: Free
Availability: All Countries or Regions
```

## 6. 📝 App Store Metadata

### 6.1 App Description (Norsk)
```
VO2 Health er den ultimate appen for å måle og forbedre din kondisjon gjennom nøyaktig VO2 Max-testing.

🏃‍♂️ 6-Minutters Test
• Nøyaktig VO2 Max-beregning
• GPS-tracking av treningsruter
• Personlig fremgangsoppfølging

🏆 Regionale Leaderboards
• Sammenlign deg med andre i ditt område
• Kommune, fylke og nasjonale rangeringer
• Kjendiser som Jakob Ingebrigtsen og Karsten Warholm

📊 Detaljert Analyse
• Linjegrafer over tid
• Treningsstatistikk og mål
• Labtest-opplasting og lagring

🔒 Sikker og Privat
• GDPR-kompatibel
• Sikker datalagring
• Ingen data deles med tredjeparter

Perfekt for løpere, syklister, svømmere og alle som vil forbedre sin kondisjon!

Last ned VO2 Health i dag og start din reise mot bedre kondisjon! 🚀
```

### 6.2 Keywords
```
VO2, kondisjon, trening, løping, sykling, svømming, fitness, helse, 6-minutter test, leaderboard, regionale, norske idretter, Jakob Ingebrigtsen, Karsten Warholm, Therese Johaug, GPS tracking, treningsanalyse, VO2 Max, kondisjonstest
```

### 6.3 Support URL
```
https://vo2connect.no/support
```

### 6.4 Marketing URL
```
https://vo2connect.no
```

## 7. 🔒 Privacy & Legal

### 7.1 Privacy Policy URL
```
https://vo2connect.no/privacy-policy
```

### 7.2 App Privacy Details
```yaml
Data Used to Track You:
- None

Data Linked to You:
- Contact Info: Yes (Email, username)
- Health & Fitness: Yes (VO2 Max, workout data)
- Location: Yes (GPS during workouts, municipality/county)
- Usage Data: Yes (App analytics, crash reports)
- Diagnostics: Yes (Performance data, error reports)

Data Not Linked to You:
- None

Data Not Collected:
- Financial Info
- Purchases
- Other User Content
- Other Usage Data
- Other Diagnostic Data
```

## 8. 📱 App Store Review Information

### 8.1 Contact Information
```yaml
First Name: [Ditt fornavn]
Last Name: [Ditt etternavn]
Phone: [Ditt telefonnummer]
Email: review@vo2connect.no
```

### 8.2 Demo Account
```yaml
Username: demo@vo2connect.no
Password: Demo123!
```

### 8.3 Notes for Review
```
VO2 Health er en helse- og treningsapp som bruker 6-minutters test for å beregne VO2 Max.

Viktige punkter for review:
1. Appen samler inn helsedata (VO2 Max, trening) - dette er nødvendig for funksjonalitet
2. Lokasjonsdata brukes kun for GPS-tracking under trening og regionale leaderboards
3. Alle data er GDPR-kompatible og sikre
4. Appen er ikke en medisinsk enhet - resultater er estimater
5. Brukere må være 13+ år

Demo-konto gir tilgang til alle funksjoner for testing.
```

## 9. 🚀 Submit for Review

### 9.1 Final Checklist
- [ ] App kompilerer uten feil
- [ ] App icon (alle størrelser) ✅
- [ ] Launch screen ✅
- [ ] Screenshots (alle enheter)
- [ ] Privacy policy URL ✅
- [ ] Terms of service URL ✅
- [ ] App Store Connect metadata ✅
- [ ] Code signing setup ✅
- [ ] Test på fysisk enhet ✅

### 9.2 Archive & Upload
```bash
# I Xcode:
1. Product > Archive
2. Distribute App > App Store Connect
3. Upload > Next
4. Følg code signing wizard
5. Upload til App Store Connect
```

### 9.3 Submit for Review
```bash
# I App Store Connect:
1. My Apps > VO2 Health
2. Prepare for Submission
3. Fyll ut all metadata
4. Last opp screenshots
5. Submit for Review
```

## 10. 📞 Support & Kontakt

### 10.1 Teknisk Support
```yaml
Email: support@vo2connect.no
Website: https://vo2connect.no/support
Response Time: 24-48 timer
```

### 10.2 Privacy & Legal
```yaml
Privacy: privacy@vo2connect.no
Terms: terms@vo2connect.no
DPO: dpo@vo2connect.no
```

### 10.3 App Store Review
```yaml
Review Team: review@vo2connect.no
Demo Account: demo@vo2connect.no / Demo123!
```

## 🎯 Neste Steg

1. **Generer app icons** fra SVG-filen
2. **Host privacy policy** på nettside
3. **Ta screenshots** for alle enheter
4. **Sett opp App Store Connect**
5. **Archive og upload** appen
6. **Submit for review**

## ⏱️ Estimert Tid

- **App Icons:** 1-2 timer
- **Hosting:** 2-4 timer
- **Screenshots:** 2-3 timer
- **App Store Connect:** 4-6 timer
- **Total:** 9-15 timer

---

**Lykke til med App Store-opplastingen! 🚀**

Hvis du trenger hjelp med noen av disse stegene, ikke nøl med å spørre! 😊
