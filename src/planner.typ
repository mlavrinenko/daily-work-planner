// Configuration via --input parameters
#let weeks = int(sys.inputs.at("week-count", default: "3"))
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
#let end-hour = 20
#let hour-count = end-hour - start-hour // 9 hours
#let row-count = 8

#let checkbox-col-width = 0.5cm
#let checkbox-gap = 0.2cm
#let header-height = 1cm
#let timeline-height = 0.45cm // space for tick marks + labels
#let marking-gap = 0.09cm // gap between writing line and marking line (for pencil marks)

#let day-section(name, week, day-idx, section-height) = {
  // Header: [XX] Day Name (Adjective Animal)
  let week-label = if week + 1 < 10 { "0" + str(week + 1) } else { str(week + 1) }
  let pair = fun-name(week, day-idx)

  box(height: section-height, width: 100%, {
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
      let avail = section-height - header-height
      let row-h = avail / row-count

      let line-x = checkbox-col-width + checkbox-gap
      let line-w = size.width - line-x

      for i in range(row-count) {
        let y = row-h * i

        // Layout: writing space | writing line | marking-gap | marking line | timeline ticks+labels
        let cb-size = 0.3cm
        let marking-y = y + row-h - timeline-height
        let writing-line-y = marking-y - marking-gap

        // Checkbox on the left (bottom aligned to writing line)
        place(
          top + left,
          dy: writing-line-y - cb-size,
          dx: (checkbox-col-width - cb-size) / 2,
          rect(
            width: cb-size,
            height: cb-size,
            radius: 1pt,
            fill: white,
            stroke: 0.5pt + black,
          ),
        )

        // Writing line (solid, for task names)
        place(
          top + left,
          dy: writing-line-y,
          dx: line-x,
          line(length: line-w, stroke: 0.5pt + black),
        )

        // Marking line (solid, for filling in time blocks)
        place(
          top + left,
          dy: marking-y,
          dx: line-x,
          line(length: line-w, stroke: 0.5pt + black),
        )

        // Timeline ruler with ticks and labels
        let tick-y = marking-y + 0.5pt
        let half-tick = 0.12cm
        let full-tick = 0.07cm

        for h in range(hour-count + 1) {
          // Full hour tick
          let tick-x = line-x + line-w * h / hour-count
          place(
            top + left,
            dy: tick-y,
            dx: tick-x,
            line(length: full-tick, angle: 90deg, stroke: 0.4pt + luma(60)),
          )
          // Hour label
          let hour-label = str(start-hour + h)
          place(
            top + left,
            dy: tick-y + full-tick,
            dx: tick-x,
            move(
              dy: 0.05em,
              dx: -0.3em,
              text(size: 5pt, fill: luma(100), hour-label),
            ),
          )

          // Half-hour tick (skip after last hour)
          if h < hour-count {
            let half-x = line-x + line-w * (h + 0.5) / hour-count
            place(
              top + left,
              dy: tick-y,
              dx: half-x,
              line(length: half-tick, angle: 90deg, stroke: 0.3pt + luma(120)),
            )
          }
        }
      }
    })
  })
}

#let day-gap = 0.4cm
#let days-per-page = 2

// Precompute section height from known page dimensions
// A5 height = 210mm, minus top+bottom margins
#let page-content-height = 210mm - 0.7cm - 0.7cm
#let section-height = (page-content-height - day-gap * (days-per-page - 1)) / days-per-page

// Collect all days across weeks
#let all-days = {
  let result = ()
  for week in range(start-week, start-week + weeks) {
    for (i, day) in days.enumerate() {
      result.push((name: day, week: week, day-idx: i))
    }
  }
  result
}

// Generate pages with two days each
#set block(spacing: 0pt)
#set par(spacing: 0pt, leading: 0pt)
#for (idx, d) in all-days.enumerate() {
  if calc.rem(idx, 2) == 0 {
    if idx > 0 { pagebreak() }
    day-section(d.name, d.week, d.day-idx, section-height)
    v(day-gap)
  } else {
    day-section(d.name, d.week, d.day-idx, section-height)
  }
}
