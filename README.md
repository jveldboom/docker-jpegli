# Docker jpegli
Run Google's [jpegli](https://github.com/google/jpegli) JPEG encoder and decoder in Docker.

jpegli makes standard JPEGs that open in any viewer, with better compression than typical JPEG encoders at the same visual quality. It comes from the team behind [Guetzli](https://github.com/google/guetzli) and runs at normal encoder speed instead of taking about a minute per megapixel.

jpegli has no tagged releases and few distribution packages, so this image builds it from a pinned upstream commit. Images are published for `linux/amd64` and `linux/arm64`.

## Usage
```sh
docker run --rm -v "$(pwd):/data" ghcr.io/jveldboom/docker-jpegli:latest \
  input.png output.jpg
```

The input can be PNG, APNG, GIF, JPEG, PPM, PNM, PFM, PAM or PGX.

## Examples
```sh
# default: visually lossless (distance 1.0)
docker run --rm -v "$(pwd):/data" ghcr.io/jveldboom/docker-jpegli:latest \
  ./samples/bees.png ./samples/bees-out.jpg

# smaller file, about the same measured quality as Guetzli --quality 85
docker run --rm -v "$(pwd):/data" ghcr.io/jveldboom/docker-jpegli:latest \
  ./samples/bees.png ./samples/bees-out-d2.2.jpg --distance 2.2
```

Original | Default | `--distance 2.2`
:------------: | :-------------: | :-------------:
<img src="./samples/bees.png" alt="Original" width="250"><br>177 KB | <img src="./samples/bees-out.jpg" alt="Default" width="250"><br>27 KB | <img src="./samples/bees-out-d2.2.jpg" alt="Distance 2.2" width="250"><br>17 KB
<img src="./samples/rose.jpg" alt="Original" width="250"><br>219 KB | <img src="./samples/rose-out.jpg" alt="Default" width="250"><br>166 KB | <img src="./samples/rose-out-d2.2.jpg" alt="Distance 2.2" width="250"><br>92 KB
<img src="./samples/self-portrait.jpg" alt="Original" width="250"><br>1,340 KB | <img src="./samples/self-portrait-out.jpg" alt="Default" width="250"><br>1,236 KB | <img src="./samples/self-portrait-out-d2.2.jpg" alt="Distance 2.2" width="250"><br>729 KB

Each image took about a third of a second to encode. Recompressing a file that's already a JPEG (rose, self-portrait) saves less than encoding from a lossless source like PNG (bees).

### Choosing quality
By default jpegli targets a [Butteraugli](https://github.com/google/butteraugli) distance of `1.0`, meaning visually lossless. Use either `--distance` or `--quality`, not both:

```sh
# smaller file, still high quality (recommended range is 0.5 to 3.0)
docker run --rm -v "$(pwd):/data" ghcr.io/jveldboom/docker-jpegli:latest \
  input.png output.jpg --distance 1.5

# libjpeg-style quality (recommended range is 68 to 96; default is 90)
docker run --rm -v "$(pwd):/data" ghcr.io/jveldboom/docker-jpegli:latest \
  input.png output.jpg --quality 85
```

See all options with `--help`, and add `-v` or `-v -v` for advanced ones.

### Coming from Guetzli
jpegli's `--quality` numbers don't mean the same as Guetzli's. Guetzli's `--quality 85` targets a Butteraugli distance of 1.9, while jpegli's `--quality 85` targets 1.45, a higher quality and larger file. To match Guetzli, use `--distance` instead.

This table gives the distance each Guetzli quality setting *aims for*:

| Guetzli `--quality` | jpegli `--distance` |
| --- | --- |
| 84 | 1.95 |
| 85 | 1.9 |
| 90 | 1.47 |
| 95 | 0.97 |

In practice Guetzli lands a little below its target, probably because it uses an older version of Butteraugli than jpegli. On the [Guetzli image's](https://github.com/jveldboom/docker-google-guetzli) samples, scored with SSIMULACRA 2, Guetzli's `--quality 85` output measured about the same as jpegli's `--distance 2.2`:

- `--distance 1.9` gives slightly *better* quality than Guetzli q85, at about the same file size.
- `--distance 2.2` gives about the *same* quality as Guetzli q85, with files 11–14% smaller.

Either way, jpegli takes about 0.35 s per image instead of about a minute.

### Decoding
The image also includes `djpegli`:

```sh
docker run --rm -v "$(pwd):/data" --entrypoint djpegli \
  ghcr.io/jveldboom/docker-jpegli:latest input.jpg output.png
```

### File ownership
The container runs as root, so on Linux hosts output files are owned by root. To keep your own ownership, add `--user "$(id -u):$(id -g)"`.

## Image tags
| Tag | Meaning |
| --- | --- |
| `latest` | Most recent release |
| `1.2.3` | A specific release of this image |
| `jpegli-abc1234` | The latest image built from upstream jpegli commit `abc1234` |

## How updates work
- **jpegli:** a weekly workflow (`update-jpegli`) opens a pull request when the upstream jpegli `main` branch has moved past the pinned commit.
- **Base image and actions:** Dependabot opens monthly pull requests.

Merging a change to the `Dockerfile` publishes a new release.

## Contributing

### Build the image locally
```sh
docker build -t docker-jpegli .

docker run --rm -v "$(pwd):/data" docker-jpegli \
  ./samples/bees.png ./samples/bees-out.jpg

docker image ls docker-jpegli
```

## License
This repository is [MIT licensed](./LICENSE). The image contains jpegli (BSD-3-Clause) and code from Highway and libjpeg-turbo; their license notices are included in the image under `/usr/share/licenses/`.
