// --- 設定セクション ---
#import "@preview/cetz:0.5.0"
#import "@preview/equate:0.3.3": equate
#import "@preview/codly:2.0.0" as codly
#import "@preview/codly-languages:0.1.8": codly-languages
#import "@preview/physica:0.9.8": *
#show: super-T-as-transpose
#import "@preview/rubby:0.10.2": *
#let ruby = get-ruby(
  size: 0.5em,         // Ruby font size
  dy: 0pt,             // Vertical offset of the ruby
  pos: top,            // Ruby position (top or bottom)
  alignment: "center", // Ruby alignment ("center", "start", "between", "around")
  delimiter: "|",      // The delimiter between words
  auto-spacing: true,  // Automatically add necessary space around words
)

// 色のエイリアス
#let gkms = rgb("#f39800")
#let saki = rgb("#e30f25")
#let temari = rgb("0c7bbb")
#let kotone = rgb("#f8c112")
#let lilja = rgb("#eafdff")
#let sumika = rgb("#7cfc00")
#let china = rgb("f68b1f")
#let hiro = rgb("#00afcc")
#let ume = rgb("ea533a")
#let misuzu = rgb("#7a99cf")
#let mao = rgb("#7f1184")
#let rinami = rgb("#f6adc6")
#let sena = rgb("f6ae54")
#let tsubame = rgb("7b68ee")
#let yu = rgb("#f0f8ff")

// エイリアス・補助定義
#let s = h(0.25em)
#let ds = h(0.125em)
#let S = h(0.75em)
#let t(it) = text(font: "Tsukushi B Round Gothic", it)
#let tb(it) = text(font: "Tsukushi B Round Gothic", weight: "bold", it)
#let lar(it) = math.attach(math.stretch(math.arrow.r), b: it)
#let asm(body) = [*Assume.* \ #h(1em) #body]
#let clm(body) = [*Claim.* \ #h(1em) #body]
#let olr(l, r) = $lr((#l, #r))$
#let clr(l, r) = $lr([#l, #r])$
#let lolr(l, r) = $lr((#l, #r])$
#let rolr(l, r) = $lr([#l, #r))$
#let iff = math.arrow.l.r.double
#let liff = math.arrow.l.r.double.long
#let pm = math.plus.minus
#let uif = math.upright("if")
#let Exists(..args) = math.attach(
  args.pos().join([,#s]),
  tl: sym.exists,
  ..args.named(),
)
#let Forall(..args) = math.attach(
  args.pos().join([,#s]),
  tl: sym.forall,
  ..args.named(),
)
#let upr(it) = math.upright(it)
#let GL(n, X)= $upr("GL")(#n, #X)$
#let hfrac(a, b)= math.frac(a, b, style: "horizontal")
#let bij = math.upright("bijective")
#let inj = math.upright("injective")
#let surj = math.upright("surjective")

// --- ページ補足欄用メタデータ関数 ---
#let page-note(body) = [#metadata(body) <page-note>]

// --- カウンターの定義 ---
#let ch-counter = counter("chapter-counter")
#let sec-counter = counter("section-counter")
#let thm-counter = counter("theorem-counter")
#let exc-counter = counter("exercise-counter")
#let use-sec-state = state("use-sec", true)

#let project(
  title: none,
  author: none,
  id: none,
  date: auto,          // auto: 本日の日付, none: 非表示, テキスト指定可
  show-outline: false,
  theme-color: gkms,
  chapter: auto,       // auto: use-secがtrueなら1、falseなら0で初期化
  start-sec: 0,        // 節番号の初期値
  use-sec: true,       // true: 章.節.番号 (1.1.1) / false: 章.番号 (1.1)
  cover: false,        // true: 独立した表紙ページを作成 / false: 1ページ目冒頭にインライン表示
  subnum: true,
  body
) = {
  // カウンターの初期化
  let init-ch = if chapter == auto { if use-sec { 1 } else { 0 } } else { chapter }
  ch-counter.update(init-ch)
  sec-counter.update(start-sec)
  thm-counter.update(0)
  exc-counter.update(0)
  use-sec-state.update(use-sec)
  counter(math.equation).update(0)

  show: equate.with(breakable: true, sub-numbering: false, number-mode: "label")
  set math.equation(
    numbering: (..nums) => context {
      let n = nums.pos().map(str).join(".")
      if subnum {
        let ch = ch-counter.get().first()
        [(#ch.#n)]
      } else {
        [(#n)]
      }
    }
  )
  show math.equation.where(block: true): set block(breakable: true)
  show math.equation: it => {
    show text: txt => {
      if txt.has("text") and txt.text.clusters().any(c => c > "\u{007f}") {
        set text(
          font: ("Tsukushi B Round Gothic", "IBM Plex Sans JP", "Harano Aji Gothic"), 
          style: "normal"
        )
        txt
      } else {
        txt
      }
    }
    it
  }
  
  show: codly.lang-set_(languages: codly-languages)
  show raw.where(block: true): codly.new
  show: codly.theme("github-light", accent: mao)

  // メタデータの設定
  set document(
    title: if title != none { title } else { "Document" },
    author: if author != none { author } else { () }
  )

  // 基本ページ設定（本文用）
  set page(
    paper: "a4", 
    margin: (top: 25mm, bottom: 25mm, x: 25mm),
    header: context {
      align(right)[
        #text(size: 9pt, fill: luma(100), font: "IBM Plex Sans JP")[
          #counter(page).display("1")
        ]
      ]
    },
    footer: context {
      // 現在のページ番号を取得
      let current-page = counter(page).get().first()
      
      // ドキュメント内の全 <page-note> から、現在のページにあるものを抽出
      let notes = query(<page-note>).filter(item => item.location().page() == current-page)
      
      // そのページに書かれた補足テキストを結合（複数ある場合は改行またはスラッシュ区切り）
      let note-content = if notes.len() > 0 {
        notes.map(it => it.value).join(" / ")
      } else {
        ""
      }

      block(width: 100%)[
        #line(length: 100%, stroke: 0.4pt + luma(180))
        #v(-4pt)
        #grid(
          columns: (1fr, auto),
          align(left)[
            #text(size: 8pt, fill: luma(80), font: "IBM Plex Sans JP")[
              #note-content
            ]
          ]
        )
      ]
    }
  )
  
  // デフォルトフォント
  set text(
    font: ("Tsukushi B Round Gothic", "IBM Plex Sans JP", "Harano Aji Gothic"), 
    weight: 400, 
    size: 10.5pt, 
    lang: "ja",
    hyphenate: true
  )

  // 見出しのデザイン設定
  set heading(numbering: "1.1. ")
  show heading: it => {
    let num = if it.numbering != none { counter(heading).display(it.numbering) }
    if it.level == 1 {
      block(
        width: 100%,
        fill: theme-color,
        inset: 6pt,
        radius: 0pt,
        text(fill: white, font: "IBM Plex Sans JP", weight: "semibold", size: 1.1em)[#num #it.body]
      )
    } else {
      block(
        width: 100%,
        above: 1.5em,
        below: 1em,
        text(fill: theme-color.darken(20%), font: "IBM Plex Sans JP", weight: "semibold", size: 1.1em)[#num #it.body]
      )
    }
  }

  // --- タイトル表示の制御 ---
  let has-title-info = (title, author, id, date).any(x => x not in (none, ""))

  if has-title-info {
    if cover {
      // 1. 独立した表紙ページを作成（改ページあり・ヘッダーなし・本文を1ページ目としてカウント）
      page(header: none, footer: none)[
        #align(center + horizon)[
          #if title not in (none, "") [
            #text(size: 2.2em, weight: "bold", font: "IBM Plex Sans JP")[#title]
            #v(2em)
          ]
          
          #if author not in (none, "") or id not in (none, "") [
            #text(size: 1.2em)[
              #if author not in (none, "") [ #author ]
              #if id not in (none, "") [
                #(if author not in (none, "") { "（学籍番号: " + id + "）" } else { "学籍番号: " + id })
              ]
            ]
            #v(0.8em)
          ]
          
          #if date not in (none, "") [
            #text(size: 1.1em)[
              #if date == auto { datetime.today().display("[year]年[month]月[day]日") } else { date }
            ]
          ]
        ]
        #counter(page).update(0)
      ]

      if show-outline {
        outline(indent: auto)
        pagebreak()
      }
    } else {
      // 2. 表紙なし（1ページ目冒頭にタイトルのヘッダーブロックを置く）
      align(center)[
        #if title not in (none, "") [
          #text(size: 1.8em, weight: "bold", font: "IBM Plex Sans JP")[#title]
          #v(0.8em)
        ]
        
        #if author not in (none, "") or id not in (none, "") [
          #text(size: 1em)[
            #if author not in (none, "") [ #author ]
            #if id not in (none, "") [
              #(if author not in (none, "") { "（学籍番号: " + id + "）" } else { "学籍番号: " + id })
            ]
          ]
          #v(0.4em)
        ]
        
        #if date not in (none, "") [
          #text(size: 1em)[
            #if date == auto { datetime.today().display("[year]年[month]月[day]日") } else { date }
          ]
          #v(0.4em)
        ]
        
        #v(1.5em)
      ]

      if show-outline {
        outline(indent: auto)
        v(1.5em)
      }
    }
  }

  set par(justify: true, first-line-indent: 1em)
  body
}

// --- コンポーネント定義 ---

#let title-fill(base-color) = {
  gradient.linear(
    (base-color, 0%),
    (base-color, 69.9%),
    (base-color.lighten(20%), 70.1%),
    (base-color.lighten(60%), 100%),
    angle: 30deg
  )
}

// 汎用枠（tbox）
#let tbox(title: "", color: gkms, body) = {
  let r = 6pt
  // 背景色の明度に合わせてタイトル文字色を自動選定（補正例）
  let title-text-color = if color == lilja { black } else { white }

  block(
    width: 100%,
    fill: color.lighten(95%),
    stroke: 0.5pt + color,
    radius: (top-right: r, bottom-left: r),
    clip: true,
    spacing: 1.2em,
    breakable: true,
  )[
    #if title != "" {
      block(
        width: 100%, 
        fill: title-fill(color), 
        inset: 6pt, 
        radius: (top-right: r, bottom: 0pt), 
        text(fill: title-text-color, font: "IBM Plex Sans JP", weight: 700, size: 1.1em)[#title]
      )
    }
    #block(width: 100%, inset: (x: 10.5pt, top: 0pt, bottom: 10.5pt), body)
  ]
}

// バナー
#let banner(title: "", color: gkms, text-color: white, body) = {
  let r = 6pt
  block(
    width: 100%,
    clip: true,
    spacing: 1.2em,
    breakable: true,
  )[
    #if title != "" {
      block(
        width: 100%, 
        fill: title-fill(color), 
        inset: 6pt, 
        radius: (top-right: r, bottom-left: r), 
        text(fill: text-color, font: "IBM Plex Sans JP", weight: 700, size: 1.1em)[#title]
      )
    }
    #block(width: 100%, inset: (x: 10.5pt, top: 2pt, bottom: 10.5pt), body)
  ]
}

// バナー 2
#let banner2(title: "", color: white, text-color: black, body) = {
  let r = 6pt
  block(
    width: 100%,
    clip: true,
    spacing: 1.2em,
    breakable: true,
  )[
    #if title != "" {
      block(
        width: 100%, 
        fill: title-fill(color), 
        inset: 6pt, 
        radius: (top-right: r, bottom-left: r), 
        text(fill: text-color, font: "Tsukushi B Round Gothic", weight: 700, size: 1.1em)[#title]
      )
    }
    #block(width: 100%, inset: (x: 10.5pt, top: 2pt, bottom: 10.5pt), body)
  ]
}

// --- banner3（見出しヘッダー：use-sec に応じて節または章を+1し、配下の番号をリセット） ---
#let banner3(title: "", color: gkms, text-color: white) = {
  context {
    if use-sec-state.get() {
      sec-counter.step()
    } else {
      ch-counter.step()
      counter(math.equation).update(0)
    }
  }
  thm-counter.update(0)
  exc-counter.update(0)
  
  let r = 6pt
  context {
    let ch = ch-counter.get().first()
    let sec = sec-counter.get().first()
    let num-text = if use-sec-state.get() { [#ch.#sec] } else { [#ch] }
    let header-text = if title != "" [ #num-text #s #title ] else [ #num-text ]
    
    block(
      width: 100%,
      clip: true,
      spacing: 1.2em,
      breakable: true,
    )[
      #block(
        width: 100%, 
        fill: title-fill(color), 
        inset: 6pt, 
        radius: (top-right: r, bottom-left: r), 
        text(fill: text-color, font: "IBM Plex Sans JP", weight: 700, size: 1.4em)[#header-text]
      )
    ]
  }
}

// リスト・レイアウト補助
#let enum1(body) = {
  set enum(body-indent: 0.5em, numbering: n => text(font: "New Computer Modern Math")[(#n)])
  body
}

#let enum2(body) = {
  set enum(body-indent: 0.5em, numbering: "(i)")
  body
}

#let centerize(body) = {
  set par(first-line-indent: 0pt)
  align(center, body)
}

// cases の反転
// thanks to https://stackoverflow.com/questions/76134283/how-do-i-reverse-the-cases-function 0v0
#let sesac(..arr, spacing: 6pt) = {
  box($ lr(#stack(dir: ttb, spacing: spacing, ..arr.pos().map(item => align(left, $ #item $))) }) $, )
}

#let note(title: "note", color: lilja) = context {
  let line-width = 3.5pt
  let pad-x = 12pt
  let pad-y = 6pt
  
  // lilja / yu のような淡色の場合の処理
  let is-light = color in (lilja, yu)
  let text-color = if is-light { black } else { white }
  let poly-stroke = if is-light { 0.6pt + color.darken(20%) } else { none }

  let header-text = text(fill: text-color, weight: "bold", title)
  let ts = measure(header-text)
  
  let header-h = ts.height + pad-y * 2
  let w = ts.width + pad-x * 2
  let dx = header-h / calc.tan(60deg)
  let half-line = line-width / 2
  
  block(width: 100%, height: header-h, below: 0.8em)[
    #place(top + left)[
      #polygon(
        fill: color,
        stroke: poly-stroke,
        (-half-line, 0pt), (w + dx, 0pt), (w, header-h), (-half-line, header-h),
      )
    ]
    #place(top + left, dx: pad-x, dy: pad-y)[#header-text]
  ]
}

// 問題用ボックス
#let problem-box(title, body, color: black) = context {
  let line-width = 3.5pt
  let pad-x = 12pt
  let pad-y = 6pt
  
  let header-text = text(fill: white, weight: "bold", title)
  let ts = measure(header-text)
  
  let header-h = ts.height + pad-y * 2
  let w = ts.width + pad-x * 2
  let dx = header-h / calc.tan(60deg)
  let half-line = line-width / 2
  
  block(width: 100%, breakable: true)[
    #block(width: 100%, height: header-h, below: 0pt)[
      #place(top + left)[
        #polygon(
          fill: color, stroke: none,
          (-half-line, 0pt), (w + dx, 0pt), (w, header-h), (-half-line, header-h),
        )
      ]
      #place(top + left, dx: pad-x, dy: pad-y)[#header-text]
    ]
    #v(-1pt)
    #block(
      width: 100%,
      stroke: (left: line-width + color),
      inset: (left: 12pt, top: 8pt, bottom: 4pt),
      above: 0pt,
      body
    )
  ]
}

// 証明環境
#let proof(
  body,
  note: none,
  title: "proof",
  color: china,
  qed: true,
) = context {
  let line-width = 3.5pt
  let pad-x = 12pt
  let pad-y = 6pt
  
  let header-text = text(fill: white, weight: "bold", title)
  let ts = measure(header-text)
  
  let header-h = ts.height + pad-y * 2
  let w = ts.width + pad-x * 2
  let dx = header-h / calc.tan(60deg)
  let half-line = line-width / 2
  
  let inner-content = if note != none {
    grid(
      columns: (4fr, 1fr),
      gutter: 1.2em,
      grid.cell(
        block(width: 100%)[
          #body
          #if qed [ #h(1fr) $square$ ]
        ]
      ),
      grid.cell(
        stroke: (left: 0.5pt + luma(180)),
        inset: (left: 0.8em),
        [
          #set text(size: 0.9em, fill: luma(80))
          #block(width: 100%)[#note]
        ]
      )
    )
  } else [
    #body
    #if qed [ #h(1fr) $square$ ]
  ]

  block(
    width: 100%,
    breakable: true,
    [
      #block(
        width: 100%,
        height: header-h,
        below: 0pt,
        [
          #place(top + left)[
            #polygon(
              fill: color,
              stroke: none,
              (-half-line, 0pt),
              (w + dx, 0pt),
              (w, header-h),
              (-half-line, header-h),
            )
          ]
          #place(top + left, dx: pad-x, dy: pad-y)[
            #header-text
          ]
        ]
      )
      
      #v(-1pt)
      
      #block(
        width: 100%,
        stroke: (left: line-width + color),
        inset: (left: 12pt, top: 8pt, bottom: 6pt, right: 10pt),
        above: 0pt,
        inner-content
      )
    ]
  )
}

// --- 定理環境用ヘルパー ---
#let make-thm-box(env-name, title, color, body) = {
  thm-counter.step()
  context {
    let ch = ch-counter.get().first()
    let sec = sec-counter.get().first()
    let thm-num = thm-counter.get().first()
    let full-num = if use-sec-state.get() {
      [#ch.#sec.#thm-num]
    } else {
      [#ch.#thm-num]
    }
    
    let box-title = if title == none [ #env-name #full-num ] else [ #env-name #full-num (#title) ]
    tbox(title: box-title, color: color, body)
  }
}

#let make-exc-box(env-name, title, color, body) = {
  exc-counter.step()
  context {
    let ch = ch-counter.get().first()
    let sec = sec-counter.get().first()
    let exc-num = exc-counter.get().first()
    let full-num = if use-sec-state.get() {
      [#ch.#sec.#exc-num]
    } else {
      [#ch.#exc-num]
    }
    
    let box-title = if title == none [ #env-name #full-num ] else [ #env-name #full-num (#title) ]
    tbox(title: box-title, color: color, body)
  }
}

#let def(title: none, color: temari, body) = make-thm-box("Def", title, color, body)
#let thm(title: none, color: hiro, body) = make-thm-box("Thm", title, color, body)
#let lem(title: none, color: saki, body) = make-thm-box("Lem", title, color, body)
#let cor(title: none, color: misuzu, body) = make-thm-box("Cor", title, color, body)
#let prop(title: none, color: kotone, body) = make-thm-box("Prop", title, color, body)
#let exm(title: none, color: sumika, body) = make-thm-box("Exm", title, color, body)
#let exc(title: none, color: rinami, body) = make-exc-box("Exc", title, color, body)
#let sol(body, note: none, color: mao, qed: true) = proof(body, note: note, title: "solution", color: color, qed: qed)

// #page-note でフッターを編集
// #proof の使い方は #proof(note: [hoge])[huga]
