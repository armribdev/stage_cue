# Outils du pack d'analyse automatique (ADR 0029)

Scripts Python qui **produisent** les artefacts du pack de modèles (voir
[0029](../../docs/decisions/0029-analyse-automatique-des-tags-sur-l-appareil.md)).
Ils ne sont pas exécutés par l'application.

| Script | Rôle |
| --- | --- |
| `export_muq.py` | Exporte la partie audio de MuQ-MuLan en ONNX (`torch.stft` remplacé par une conv1d DFT équivalente à 3e-6) → `muq_audio.onnx` (fp32, ~1,29 Go) |
| `quantize_muq.py` | Quantification int8 des seuls `MatMul`, par canal → `muq_audio_int8.onnx` (~480 Mo) |
| `gen_text_latents.py` | Vecteurs texte des 15 ambiances → `text_latents.f32` (15 × 512 float32, ~31 Ko, versionné dans `assets/autotag/`) |
| `reference_zero_shot.py` | Référence Python (MuQ-MuLan complet, fp32) pour comparer le Dart |
| `make_test_model.py` | Mini-modèle `y = 2x` pour les tests de `OnnxSession` (`test/fixtures/autotag/double.onnx`) |
| `validate_ref.py` / `validate_compare.py` | Plan de validation (3 clips à 15/45/75 %) et comparaison Dart ↔ Python |

Dépendances Python : `torch`, `muq`, `onnx`, `onnxruntime`, `librosa`, `soundfile`, `scipy`.

`assets/autotag/text_latents.f32` est livré avec l'application (minuscule, et lié au
code Dart par l'ordre des moods : `kMoods`). Les modèles ONNX, eux, ne le sont jamais (pack
téléchargé). Les JSON de validation (`val_plan.json`, `val_dart.json`) contiennent des
chemins de la bibliothèque personnelle de l'auteur et ne sont pas versionnés : on les
régénère avec `validate_ref.py` sur sa propre liste de fichiers.

SHA-256 du pack de référence (spike du 2026-11-03) :
- `muq_audio_int8.onnx` : `07551cf238af72eee52778f6b8e665efab9f2ad128b3602b635cf215260f6a2a`
- `assets/autotag/text_latents.f32` : `de33e54546ec3a03d09ed24aefa60d669c17062ed65011968aac8d1a114343b4`

## Tests qui exigent le pack

`test/core/autotag/muq_analyzer_test.dart` ne s'exécute que si `STAGE_CUE_MUQ_DIR`
désigne un dossier contenant `muq_audio_int8.onnx`, `ref_pcm.f32`,
`ref_latent_int8.f32` (clip de référence et son latent Python) et, facultativement,
`val_plan.json` (validation sur la bibliothèque, produit par `validate_ref.py`). Les
tests qui appellent ONNX Runtime ne tournent que si l'application a été construite
(`flutter build windows --debug`) ; sinon ils sont sautés avec la raison — c'est le cas
en CI. Ceux qui appellent SoLoud tournent partout : `flutter test` construit sa
bibliothèque (hook de build de flutter_soloud 5).

## Publier le pack

L'application télécharge `muq_audio_int8.onnx` depuis la release `autotag-pack-1`
(`AutoTagPackRelease.current`, `lib/core/autotag/auto_tag_pack_installer.dart`), avec
l'adresse, la taille et le SHA-256 écrits dans le binaire. Pour (re)publier :

```sh
sha256sum muq_audio_int8.onnx          # doit égaler AutoTagPackRelease.sha256
gh release create autotag-pack-1 muq_audio_int8.onnx \
  --title "Pack d'analyse automatique (MuQ-MuLan int8)" \
  --notes "Modèle MuQ-MuLan (OpenMuQ), CC BY-NC 4.0, quantifié int8 (MatMul). Usage non commercial."
```

Un nouveau modèle = un nouveau tag de release (`autotag-pack-2`), et la constante de
l'app mise à jour avec sa taille et son empreinte. Ne pas remplacer l'asset d'une
release déjà référencée par une version distribuée.
