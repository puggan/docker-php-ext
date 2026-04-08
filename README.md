# PHP Extension Repository

This repository contains Dockerfiles and a specialized build system for maintaining PHP images with specific Composer versions. 

## 🛠 Build System (`rebuild.sh`)

The repository uses a custom Bash function `build_image` to ensure that Docker tags always match the actual binaries inside the container. This prevents "tag lying" where an image might be labeled with one version but contain another.

### How it works:
1. **Local Build:** Builds the image locally using a unique temporary ID (`verify-md5-pid`).
2. **Internal Verification:** - Runs `php -r 'echo PHP_VERSION;'` inside the new image to get the exact patch version.
   - Extracts `COMPOSER_VERSION` directly from the image environment variables.
3. **Safety Guard:** If either version cannot be detected (due to a build error or restrictive entrypoint), the script **aborts** immediately to prevent incorrect tags from reaching the registry.
4. **Automated Tagging:** Generates a primary tag in the format `php<version>-c<composer-version>` and applies any requested aliases (e.g., `php8.4` or `latest`).
5. **Push:** Uses `buildx` with `--provenance=true` to push the verified image and its metadata to Docker Hub.

## 🚀 Usage

To rebuild and publish all images defined in the script:

```bash
bash ./rebuild.sh
```

## 📦 Image Tags

We use a strict tagging convention to ensure environment stability:

| Tag Type | Example | Description |
| :--- | :--- | :--- |
| **Primary** | `php8.4.14-c2.8.12` | The exact, verified versions of both PHP and Composer. |
| **Branch Alias** | `php8.4` | Points to the latest stable build of that specific PHP branch. |
| **Stable Alias** | `latest` | Points to the current recommended production PHP image. |

## ⚠️ Maintenance

These images are designed to be "self-healing" regarding security. Every time the `rebuild.sh` script is run:
* The latest OS security patches are pulled from the base Alpine/Debian images.
* PHP extensions are re-compiled against the latest available source.
* The internal verification ensures that even if a base image update changes the PHP patch version, the Docker Hub tags will update to reflect it automatically.
