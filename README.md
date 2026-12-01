project name should be 
> flash_extract



dont forget to do 
> flutter pub add provider

## Generate flashcards

The workspace upload action accepts multiple PDFs and sends them through the
PDF extraction and Gemini generation pipeline. For local development, provide
the key at launch:

```shell
flutter run -d chrome --dart-define=GEMINI_API_KEY=YOUR_GEMINI_API_KEY
```

A key compiled into a Flutter client can be extracted from the app. Use a
backend proxy to protect the key in production.
