-- Ficha del tema: tiempo de lectura y número de actividades, bajo el título de cada tema.
local function cuenta(doc)
  local palabras, act, labs, codigo, preguntas, reto = 0, 0, 0, 0, 0, false
  local ACT = { ordenar = true, clasificar = true, zonas = true, escenario = true }
  doc:walk({
    Str = function(s) palabras = palabras + 1 end,
    Div = function(d)
      for _, c in ipairs(d.classes) do
        if ACT[c] then act = act + 1 end
        if c == "laboratorio" then labs = labs + 1 end
        if c == "webex-check" then
          for _, b in ipairs(d.content) do
            if b.t == "OrderedList" or b.t == "BulletList" then preguntas = preguntas + #b.content end
          end
        end
      end
    end,
    CodeBlock = function(c)
      if c.classes:includes("huecos") or c.classes:includes("webr") then codigo = codigo + 1 end
    end,
    RawInline = function(r)
      if r.text:match("webex%-solveme") or r.text:match("webex%-select") or r.text:match("webex%-radiogroup") then preguntas = preguntas + 1 end
    end,
    Shortcode = function(sc) if sc.name == "mcq" or sc.name == "fitb" or sc.name == "torf" then preguntas = preguntas + 1 end end,
    Header = function(h)
      if pandoc.utils.stringify(h.content):match("^Reto") then reto = true end
    end,
  })
  return palabras, act, labs, codigo, preguntas, reto
end

local function item(icono, texto)
  return '<span class="ficha-item"><i class="bi bi-' .. icono .. '" aria-hidden="true"></i> ' .. texto .. '</span>'
end

function Pandoc(doc)
  if not quarto.doc.is_format("html") then return nil end
  local f = (quarto.doc.input_file or ""):match("([^/]+)%.qmd$") or ""
  local n = tonumber(f:match("^(%d%d)%-"))
  if not n or n >= 90 then return nil end
  local palabras, act, labs, codigo, preguntas, reto = cuenta(doc)
  if palabras < 300 then return nil end
  local min = math.max(5, math.floor(palabras / 200 / 5 + 0.5) * 5)
  local es = (doc.meta.lang and pandoc.utils.stringify(doc.meta.lang) or "es"):match("^en") == nil
  local partes = { item("clock", (es and "Lectura: unos " or "Reading: about ") .. min .. " min") }
  if act > 0 then table.insert(partes, item("puzzle", act .. (es and (act == 1 and " actividad" or " actividades") or (act == 1 and " activity" or " activities")))) end
  if labs > 0 then table.insert(partes, item("sliders", labs .. (es and (labs == 1 and " laboratorio" or " laboratorios") or (labs == 1 and " lab" or " labs")))) end
  if codigo > 0 then table.insert(partes, item("code-slash", codigo .. (es and (codigo == 1 and " ejercicio de código" or " ejercicios de código") or " code exercises"))) end
  if preguntas > 0 then table.insert(partes, item("patch-question", preguntas .. (es and " preguntas de autoevaluación" or " self-check questions"))) end
  if reto then table.insert(partes, item("trophy", es and "reto evaluable" or "graded challenge")) end
  local html = '<div class="ficha-tema" role="note" aria-label="' .. (es and "Ficha del tema" or "Chapter overview") .. '">' .. table.concat(partes, "") .. '</div>'
  for i, b in ipairs(doc.blocks) do
    if b.t == "Header" and b.level == 1 then
      doc.blocks:insert(i + 1, pandoc.RawBlock("html", html))
      return doc
    end
  end
  doc.blocks:insert(1, pandoc.RawBlock("html", html))
  return doc
end
