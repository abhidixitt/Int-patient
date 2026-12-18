# INT PATEINT — Marengo edition (1.2.0)

Offline personal Android app for Marengo Asia Hospitals treatment estimates. The display name remains exactly `INT PATEINT`; Android package ID remains `com.example.int_pateint`.

![INT PATEINT treatment estimate form](docs/screenshots/int-patient-home.png)

## PDF layout

Every export contains four A4 portrait pages, retaining all nonblank content from the supplied Word reference:

1. Marengo hospital brochure.
2. Editable treatment estimate, with the supplied fixed inclusions, exclusions, international patient facilities, disclaimer, letterhead and footer.
3. New Kotak Mahindra bank-details page, with the selected estimate date.
4. Selected doctor's supplied profile.

The reference rendered as four nonblank pages, so none is discarded. Reference patient details and dates are permanently redacted from the bundled clean templates. Field text is selectable and line breaks are preserved. Oversized fields are identified before export. Patient name, date and doctor are required. Other estimate fields start blank. The form follows the new reference: Date, Patient Name, Treating Doctor, Specialty, Investigations, Success Rate, Consultant Opinion, Tentative Cost, Hospital Stay and India Stay. Dates are picked as DD/MM/YYYY and printed in the reference's full weekday/month format.

## Generated PDFs

Every successful generation automatically keeps a complete PDF in app-private device storage before preview opens. Use the folder icon in the header to open **Generated PDFs**. Search by patient name or filename; tap an entry to reopen the preview, then Save PDF or Share PDF. The delete icon requires confirmation. Duplicate display filenames are supported through independent UUID storage IDs. Deleting an entry removes that app-library copy only; previously saved Downloads files and shared copies remain.

The library survives app closure, phone restarts and in-place APK updates. Uninstalling the app or clearing its data deletes the private library. Use Save PDF for copies you want outside the app. Android cloud backup is disabled for this app. There is no server, account or automatic sharing.

## Run and build

    flutter pub get
    flutter run
    flutter analyze
    flutter test
    flutter test integration_test/export_test.dart -d emulator-5554
    flutter build apk --release

`test_driver/preview.dart` is a separate fictional-data review launcher. The normal APK starts with blank patient/estimate fields. Release builds currently use Android debug signing for local installation. Configure a private release signing key before distributing an APK.

## Doctor catalog

Eight supplied profiles ship: Sumant Gupta, Anurag Aggarwal, Sushma Sharma, Ritesh Mongha, (Brig.) Sameer Kumar, Manu Shankar, Gajinder Kumar Goyal, and Tarun Sharma. Catalog records and specialties are in `lib/catalog.dart`.

To add a doctor:

1. Place the supplied single-page A4 PDF at `assets/marengo_<stable_id>.pdf`.
2. Render its only page to the matching `assets/marengo_<stable_id>.png` thumbnail.
3. Add a `Doctor('unique-id', 'Dr. Display Name', 'Exact specialty', 'assets/marengo_<stable_id>.pdf')` record in `lib/catalog.dart`.
4. Run `flutter pub get`, rebuild, select the doctor and inspect specialty, thumbnail, printed doctor fields and page 4. Missing/unreadable/multiple-page profiles produce an actionable export error.

The app uses Flutter pdf/printing and Android PDFBox locally. `tools/prepare_marengo.py` documents desktop-only reference preparation. Python and Microsoft Word are not required on the phone. `assets/brand.svg` is the custom vector brand master.

