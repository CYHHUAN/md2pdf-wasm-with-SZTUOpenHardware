// SZTU Lecture Poster Typst Layout (A3 portrait: 297mm x 420mm)
// All background glows, emblem lockup, calligraphy header, avatar placeholder, and QR codes are pure SVG.

#let poster-sans = if poster-reading {
  "Noto Serif SC"
} else if poster-has-yahei {
  ("Microsoft YaHei", "SimHei")
} else {
  ((name: "Arial", covers: "latin-in-cjk"), "SimHei")
}

#let poster-bold(size: auto, fill: white, body) = {
  set text(font: poster-sans, fill: fill)
  set text(size: size) if size != auto
  set text(weight: "bold")
  if (not poster-reading) and (not poster-has-yahei) {
    show regex("[\p{script=Han}！-･〇-〰—]+"): it => context text(
      weight: "regular",
      stroke: 0.025em + fill,
      it,
    )
    body
  } else {
    body
  }
}

#let poster-page(bio-body: [], abstract-body: []) = {
  set page(
    paper: "a3",
    width: 297mm,
    height: 420mm,
    margin: 0pt,
    header: none,
    footer: none,
    background: image("assets/poster-bg.svg", width: 100%, height: 100%, fit: "stretch"),
  )
  set text(font: poster-sans, fill: rgb("#f0f5ff"), lang: "zh")
  set par(first-line-indent: 0pt, justify: false)

  // Top-left official white shield + wordmark SVG
  place(top + left, dx: 9.5mm, dy: 9.5mm)[
    #image("assets/sztu-logo-white.svg", width: 96mm)
  ]

  // Top-right series title: SVG calligraphy for "名师进中学", crisp text for custom names
  if poster-info.series == "名师进中学" {
    place(top + right, dx: -10mm, dy: 11mm)[
      #image("assets/poster-series-mingshi.svg", width: 92mm)
    ]
  } else if poster-info.series != "" {
    place(top + right, dx: -14mm, dy: 18mm)[
      #poster-bold(size: 38pt, fill: rgb("#2eeae8"))[#poster-info.series]
    ]
  }

  // Main content container
  let bottom-pad = if poster-info.show-footer { 42mm } else { 18mm }
  pad(top: 59mm, left: 22mm, right: 20mm, bottom: bottom-pad)[
    // Lecture title block
    #if poster-info.title-label != "" [
      #poster-bold(size: 27pt, fill: rgb("#b8d4ff"))[#poster-info.title-label]
      #v(4.5mm)
    ]
    #par(leading: 0.45em)[
      #poster-bold(size: poster-info.title-size, fill: white)[#poster-info.title]
    ]

    #v(20mm)

    // Two-column layout matching 海报/2.jpg
    #grid(
      columns: (110mm, 1fr),
      column-gutter: 17mm,
      align: (top + left, top + left),
      [
        // Left column: schedule + venue
        #if poster-info.date != "" [
          #poster-bold(size: 26pt, fill: rgb("#e9f4ff"))[#poster-info.date]
          #v(3mm)
        ]
        #if poster-info.time != "" [
          #text(size: 17.5pt, fill: rgb("#dce8ff"))[#poster-info.time]
          #v(2.6mm)
        ]
        #if poster-info.venue != "" [
          #par(leading: 0.55em)[
            #text(size: 17pt, fill: rgb("#dce8ff"))[#poster-info.venue]
          ]
        ]

        // Circular speaker avatar (image / SVG placeholder / hidden)
        #if poster-info.avatar-mode == "image" [
          #v(13mm)
          #pad(left: 10mm)[
            #box(
              width: 56mm,
              height: 56mm,
              radius: 50%,
              clip: true,
              stroke: 1.5pt + rgb("#9cd6ff").transparentize(48%),
            )[
              #image(poster-info.avatar-path, width: 100%, height: 100%, fit: "cover")
            ]
          ]
        ] else if poster-info.avatar-mode == "placeholder" [
          #v(13mm)
          #pad(left: 10mm)[
            #box(
              width: 56mm,
              height: 56mm,
              radius: 50%,
              clip: true,
            )[
              #image("assets/poster-avatar-placeholder.svg", width: 100%, height: 100%, fit: "cover")
            ]
          ]
        ]

        #v(12mm)
        #line(length: 100%, stroke: 0.8pt + rgb("#8ca8eb").transparentize(30%))
        #v(5mm)

        // Speaker info block
        #text(size: 16pt, fill: rgb("#dce8ff"))[#poster-info.speaker-label]
        #v(3.5mm)
        #par(leading: 0.45em)[
          #poster-bold(size: 26pt, fill: white)[#poster-info.speaker]
        ]
        #if poster-info.speaker-title != "" [
          #v(3mm)
          #par(leading: 0.55em)[
            #text(size: 12.5pt, fill: rgb("#cddcf8"))[#poster-info.speaker-title]
          ]
        ]

        #v(5.5mm)
        #line(length: 100%, stroke: 0.8pt + rgb("#8ca8eb").transparentize(30%))
        #v(6mm)

        // Speaker biography
        #{
          set text(size: poster-info.bio-size, fill: rgb("#c2d4f8"))
          set par(justify: true, leading: 0.82em, spacing: 0.9em, first-line-indent: 0pt)
          bio-body
        }
      ],
      [
        // Right column: lecture abstract
        #poster-bold(size: 25pt, fill: white)[#poster-info.abstract-label]
        #v(7mm)
        #{
          set text(size: poster-info.abstract-size, fill: rgb("#eef4ff"))
          set par(justify: true, leading: 0.98em, spacing: 1.15em, first-line-indent: 0pt)
          abstract-body
        }
      ],
    )
  ]

  // Bottom-right footer: dual QR codes + contact block
  if poster-info.show-footer {
    let footer-items = ()
    if poster-info.qr1-path != "" {
      footer-items.push(
        box(width: 24.5mm)[
          #box(width: 24.5mm, height: 24.5mm, fill: white, inset: 0.7mm, radius: 1mm)[
            #image(poster-info.qr1-path, width: 100%, height: 100%, fit: "contain")
          ]
          #if poster-info.qr1-label != "" [
            #v(1.6mm)
            #align(center)[
              #text(size: 8.2pt, fill: rgb("#e6efff"))[#poster-info.qr1-label]
            ]
          ]
        ]
      )
    }
    if poster-info.qr2-path != "" {
      footer-items.push(
        box(width: 24.5mm)[
          #box(width: 24.5mm, height: 24.5mm, fill: white, inset: 0.7mm, radius: 1mm)[
            #image(poster-info.qr2-path, width: 100%, height: 100%, fit: "contain")
          ]
          #if poster-info.qr2-label != "" [
            #v(1.6mm)
            #align(center)[
              #text(size: 8.2pt, fill: rgb("#e6efff"))[#poster-info.qr2-label]
            ]
          ]
        ]
      )
    }

    let contact-lines = ()
    if poster-info.contact-phone != "" { contact-lines.push("咨询热线：" + poster-info.contact-phone) }
    if poster-info.contact-email != "" { contact-lines.push("咨询邮箱：" + poster-info.contact-email) }
    if poster-info.contact-web != "" { contact-lines.push("学校网址：" + poster-info.contact-web) }
    if poster-info.contact-address != "" { contact-lines.push("学校地址：" + poster-info.contact-address) }

    if contact-lines.len() > 0 {
      footer-items.push(
        box(height: 24.5mm)[
          #align(bottom + left)[
            #par(leading: 0.52em, spacing: 0.35em)[
              #text(size: 8pt, fill: rgb("#e6efff"))[
                联系我们：\
                #contact-lines.join(linebreak())
              ]
            ]
          ]
        ]
      )
    }

    if footer-items.len() > 0 {
      place(bottom + right, dx: -11mm, dy: -9.5mm)[
        #stack(dir: ltr, spacing: 3.6mm, ..footer-items)
      ]
    }
  }
}
