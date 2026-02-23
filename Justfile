# Daily Work Planner - Word List Management

# Update all word lists
update-all: update-adjectives update-animals

# Download and process adjectives from friendly-words
update-adjectives:
    @echo "Fetching adjectives from glitchdotcom/friendly-words..."
    @curl -sL 'https://raw.githubusercontent.com/glitchdotcom/friendly-words/main/words/predicates.txt' \
        | awk 'NF {print toupper(substr($0,1,1)) tolower(substr($0,2))}' \
        | sort -u \
        > src/res/adjectives.csv
    @echo "✓ Updated res/adjectives.csv ($(wc -l < src/res/adjectives.csv) words)"

# Download and process animals from dariusk/corpora
update-animals:
    @echo "Fetching animals from dariusk/corpora..."
    @curl -sL 'https://raw.githubusercontent.com/dariusk/corpora/master/data/animals/common.json' > /tmp/common.json
    @curl -sL 'https://raw.githubusercontent.com/dariusk/corpora/master/data/mythology/monsters.json' > /tmp/monsters.json
    @curl -sL 'https://raw.githubusercontent.com/dariusk/corpora/master/data/animals/dinosaurs.json' > /tmp/dinosaurs.json
    @( \
        jq -r '.animals[]' /tmp/common.json; \
        jq -r '.names[]' /tmp/monsters.json; \
        jq -r '.dinosaurs[]' /tmp/dinosaurs.json; \
    ) | grep -v ' ' \
      | awk '{print toupper(substr($0,1,1)) tolower(substr($0,2))}' \
      | sort -u \
      > src/res/animals.csv
    @rm /tmp/common.json /tmp/monsters.json /tmp/dinosaurs.json
    @echo "✓ Updated src/res/animals.csv ($(wc -l < src/res/animals.csv) words)"

# Compile with a random seed (shuffles adjective+animal names)
compile weeks="1-52":
    @echo "Compiling weeks {{ weeks }} with random seed..."
    @devbox run -- tinymist compile --root . --input "weeks={{ weeks }}" --input "seed=$(shuf -i 1-999999 -n 1)" src/planner.typ out/planner.pdf
    @echo "✓ Compiled to out/planner.pdf"

# Compile all year weeks from current week
compile-current:
    just compile $(date +%-V)-

# Clean generated files
clean:
    rm -rf out/*.pdf out/*.svg out/*.png
    @echo "✓ Cleaned output directory"

# Start preview mode
preview:
    tinymist preview src/planner.typ --input=weeks=1-3

# Compose printable file
compose:
    rm -f out/planner-book.pdf
    pdfbook2 --paper=a4paper -o 0 -i 0 -t 0 -b 0 --short-edge --no-crop --signature=4 out/planner.pdf
