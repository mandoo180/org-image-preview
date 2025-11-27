# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

org-image-preview is an Emacs Lisp package that displays remote images inline in org-mode with automatic caching. It allows users to include URLs like `[[https://example.com/image.png]]` and have them render inline, with images cached for subsequent visits.

## Architecture

The package provides remote image support through two mechanisms depending on org-mode version:

1. **Org < 9.8**: Uses advice on `org-display-inline-images` plus `:image-data-fun` link parameters
2. **Org >= 9.8**: Uses the newer `:preview` link parameter system

Key functions:
- `org-image-preview--fetch-image`: Synchronously retrieves images from cache or web using `url-retrieve-synchronously`
- `org-image-update-overlay`: Creates image overlays with proper width handling based on `org-image-actual-width`
- `org-display-user-inline-images`: Processes bracket links with `:image-data-fun` parameters

The package registers handlers for both `http` and `https` protocols.

## Development

To load the package locally in Emacs:
```elisp
(load-file "org-image-preview.el")
```

The package requires Emacs 25.1+ and depends on built-in libraries: `org`, `org-element`, `url`, `url-cache`.

## Testing

Run tests in batch mode:
```bash
emacs --batch -l test-org-image-preview.el
```

Run tests interactively in Emacs:
```elisp
(load "test-org-image-preview.el")
(test-org-image-preview-run-all)
```

## Compatibility Notes

- Provides `image-type-from-file-name` alias for Emacs < 28
- Uses `defvaralias` to handle renamed variable `org-inline-image-overlays` → `org-link-preview-overlays` in Org 9.8
