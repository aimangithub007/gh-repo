# ghrepo

Create and push GitHub repositories directly from your terminal in seconds.

`ghrepo` automates:

* Git initialization
* Initial commit creation
* GitHub repository creation
* Remote origin setup
* First push to GitHub

Perfect for quickly publishing new projects, extensions, plugins, and packages.

---

## Requirements

* Git
* GitHub CLI (`gh`)
* GitHub authenticated

Login once:

```bash
gh auth login
```

---

## Installation

Save the script as:

```bash
~/bin/ghrepo
```

Make it executable:

```bash
chmod +x ~/bin/ghrepo
```

Add to PATH:

```bash
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

Verify:

```bash
ghrepo --help
```

---

## Usage

### Create repository from current folder

```bash
ghrepo .
```

Example:

```bash
cd pi-gdrive
ghrepo .
```

Creates:

```text
https://github.com/YOUR_USERNAME/pi-gdrive
```

---

### Create repository with custom name

```bash
ghrepo my-project
```

Creates:

```text
https://github.com/YOUR_USERNAME/my-project
```

---

### Create private repository

```bash
ghrepo . --private
```

or

```bash
ghrepo my-project --private
```

---

### Create public repository

```bash
ghrepo . --public
```

Public is the default.

---

### Add description

```bash
ghrepo . --desc "Google Drive extension for Pi"
```

---

### Show help

```bash
ghrepo
```

or

```bash
ghrepo --help
```

---

## Options

| Option          | Description               |
| --------------- | ------------------------- |
| `.`             | Use current folder name   |
| `--public`      | Create public repository  |
| `--private`     | Create private repository |
| `--desc "text"` | Repository description    |
| `-h, --help`    | Show help                 |

---

## What Happens

Running:

```bash
ghrepo .
```

Automatically performs:

```text
1. git init                 (if needed)
2. git add .
3. git commit               (if needed)
4. gh repo create
5. git remote add origin
6. git push
```

Result:

```text
✓ Git initialized
✓ Initial commit created
✓ GitHub repository created
✓ Origin configured
✓ Main branch pushed
```

---

## Examples

### Publish a new Pi extension

```bash
mkdir pi-weather
cd pi-weather

echo "# Pi Weather" > README.md

ghrepo .
```

---

### Publish a Node.js package

```bash
mkdir awesome-package
cd awesome-package

npm init -y

ghrepo .
```

---

### Publish a private project

```bash
ghrepo . --private
```

---

## Notes

* Public repositories are the default.
* Existing repositories are not overwritten.
* Existing `origin` remotes are detected automatically.
* Current branch is normalized to `main`.
* Requires a successful `gh auth login`.

---

## License

MIT
