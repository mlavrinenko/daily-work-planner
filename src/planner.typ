// Configuration via --input parameters
#let weeks = int(sys.inputs.at("week-count", default: "1"))
#let start-week = int(sys.inputs.at("start-week", default: "0"))

#import "@preview/suiji:0.4.0": gen-rng-f, integers-f

// Optional seed input for randomization (pass via --input seed=N)
#let base-seed = int(sys.inputs.at("seed", default: "0"))

// Load word lists
#let adjectives = csv("res/adjectives.csv").map(row => row.at(0))
#let animals = csv("res/animals.csv").map(row => row.at(0))

// Generate a unique adjective+animal pair for a given week and day index
#let fun-name(week, day-idx) = {
  let seed = base-seed + week * 5 + day-idx + 1
  let rng = gen-rng-f(seed)
  let (rng, adj-idx) = integers-f(rng, low: 0, high: adjectives.len() - 1)
  let (rng, ani-idx) = integers-f(rng, low: 0, high: animals.len() - 1)
  adjectives.at(adj-idx) + " " + animals.at(ani-idx)
}

#set page(
  paper: "a5",
  margin: (top: 0.7cm, bottom: 0.7cm, left: 0.7cm, right: 0.7cm),
)

#set text(font: "Liberation Sans", size: 9pt)

#let days = ("Monday", "Tuesday", "Wednesday", "Thursday", "Friday")

#let start-hour = 10
#let end-hour = 19
#let slot-count = (end-hour - start-hour) * 4 + 1 // 37

#let checkbox-col-width = 0.5cm
#let checkbox-gap = 0.2cm
#let label-col-width = 1cm
#let label-gap = checkbox-gap
#let header-height = 1cm

#let day-page(name, week, day-idx) = {
  // Header: [XX] Day Name (Adjective Animal)
  let week-label = if week + 1 < 10 { "0" + str(week + 1) } else { str(week + 1) }
  let pair = fun-name(week, day-idx)

  {
    box(
      move(
        dy: 0.8pt,
        box(
          fill: black,
          radius: 2pt,
          inset: (x: 4pt, y: 3pt),
          text(size: 10pt, weight: "bold", fill: white, week-label),
        )
      )
    )
    h(6pt)
    text(size: 16pt, weight: "bold", name)
    h(6pt)
    text(size: 9pt, fill: luma(120), "(" + pair + ")")
  }

  layout(size => {
    let avail = size.height - header-height
    let row-h = avail / slot-count

    let line-area-start = checkbox-col-width + checkbox-gap
    let line-area-width = size.width - line-area-start - label-col-width - label-gap

    for i in range(slot-count) {
      let hour = start-hour + calc.floor(i / 4)
      let minute = calc.rem(i, 4) * 15
      let label = str(hour) + ":" + if minute == 0 { "00" } else { str(minute) }
      let is-solid = calc.rem(i, 2) == 0

      let y = row-h * i

      // Checkbox on the left
      let cb-size = 0.3cm
      place(
        top + left,
        dy: y + (row-h - cb-size) / 2,
        dx: (checkbox-col-width - cb-size) / 2,
        rect(
          width: cb-size,
          height: cb-size,
          radius: 1pt,
          fill: white,
          stroke: 0.5pt + luma(100),
        ),
      )

      // Horizontal line at the bottom of each row
      let line-y = y + row-h
      place(
        top + left,
        dy: line-y,
        dx: line-area-start,
        line(
          length: line-area-width,
          stroke: if is-solid {
            0.5pt + luma(0)
          } else {
            (paint: luma(170), thickness: 0.3pt, dash: "loosely-dotted")
          },
        ),
      )

      // Time label on the right
      place(
        top + right,
        dy: y + row-h - 1em,
        dx: 0pt,
        box(
          width: label-col-width,
          align(right, text(size: 6.5pt, fill: luma(100), label)),
        ),
      )
    }
  })
}

// Generate pages
#for week in range(start-week, start-week + weeks) {
  for (i, day) in days.enumerate() {
    day-page(day, week, i)
    if not (week == start-week + weeks - 1 and i == days.len() - 1) {
      pagebreak()
    }
  }
}
