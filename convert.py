import csv
from pathlib import Path


ROOT = Path(".")
IMPORT_DIR = ROOT / "import"


def find_source_file(name: str) -> Path:
    candidates = [
        ROOT / name,
        ROOT / "ml-1m" / name,
    ]
    for candidate in candidates:
        if candidate.exists():
            return candidate
    raise FileNotFoundError(f"Cannot find {name}. Put it in the project root or in ./ml-1m/")


def convert_movies() -> None:
    source = find_source_file("movies.dat")
    target = IMPORT_DIR / "movies.csv"

    with source.open(encoding="latin-1") as file_in, target.open(
        "w", newline="", encoding="utf-8"
    ) as file_out:
        writer = csv.writer(file_out)
        writer.writerow(["movieId", "title", "genres"])
        for line in file_in:
            writer.writerow(line.rstrip("\n").split("::"))


def convert_ratings() -> None:
    source = find_source_file("ratings.dat")
    target = IMPORT_DIR / "ratings.csv"

    with source.open(encoding="latin-1") as file_in, target.open(
        "w", newline="", encoding="utf-8"
    ) as file_out:
        writer = csv.writer(file_out)
        writer.writerow(["userId", "movieId", "rating", "timestamp"])
        for line in file_in:
            writer.writerow(line.rstrip("\n").split("::"))


def convert_users() -> None:
    source = find_source_file("users.dat")
    target = IMPORT_DIR / "users.csv"

    with source.open(encoding="latin-1") as file_in, target.open(
        "w", newline="", encoding="utf-8"
    ) as file_out:
        writer = csv.writer(file_out)
        writer.writerow(["userId", "gender", "age", "occupation"])
        for line in file_in:
            parts = line.rstrip("\n").split("::")
            writer.writerow(parts[:4])


def main() -> None:
    IMPORT_DIR.mkdir(parents=True, exist_ok=True)
    convert_movies()
    convert_ratings()
    convert_users()
    print("Converted MovieLens .dat files to UTF-8 CSV files in ./import")


if __name__ == "__main__":
    main()
