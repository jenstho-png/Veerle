#!/usr/bin/env bash
# Opschoning 1: labels boven kopjes uit de code en teksten minder AI.
# Draait in de map van het thema (lokaal in theme/ of via theme_bash in Shopify).
set -e

# Labels boven kopjes echt uit de markup
sed -i 's#<p class="tt-col__label tt-in">{{ section.settings.label }}</p>##' sections/tt-collectie.liquid
sed -i 's#{%- if section.settings.label != blank -%}<p class="tt-col__label tt-in">{{ section.settings.label }}</p>{%- endif -%}##' sections/tt-collecties.liquid sections/tt-contact.liquid
sed -i 's#{%- if section.settings.label != blank -%}<p class="tt-duurzaam__label tt-in">{{ section.settings.label }}</p>{%- endif -%}##' sections/tt-duurzaam.liquid sections/tt-meer.liquid sections/tt-strand.liquid
sed -i 's#{%- if section.settings.label != blank -%}<p class="tt-stickerzee__label">{{ section.settings.label }}</p>{%- endif -%}##' sections/tt-stickerzee.liquid
sed -i 's#{%- if section.settings.label != blank -%}<p class="tt-tekst__label">{{ section.settings.label }}</p>{%- endif -%}##' sections/tt-tekst.liquid
sed -i -E 's#\{%- if p\.type != blank -%\}<p class="tt-koop__label tt-in">\{\{ p\.type \}\}</p>\{%- elsif section\.settings\.label != blank -%\}<p class="tt-koop__label tt-in">\{\{ section\.settings\.label \}\}</p>\{%- endif -%\}##' sections/tt-koop.liquid
sed -i -E 's#\{%- if section\.settings\.eyebrow != blank -%\}<p class="surf-eyebrow">.*\{\{ section\.settings\.eyebrow \}\}</p>\{%- endif -%\}##' sections/surf-*.liquid
sed -i -E 's#<p class="surf-eyebrow[^"]*"[^>]*>.*\{\{ section\.settings\.eyebrow \}\}</p>##' sections/surf-*.liquid
sed -i 's#<span data-tt-uit-nr>01</span>##' sections/tt-uitgelicht.liquid

# Vaste teksten in de code
sed -i 's#<span class="tt-contact__weglabel">Bel of app</span>#<span class="tt-contact__weglabel">App ons</span>#' sections/tt-contact.liquid
sed -i 's#Geen spam. Uitschrijven kan altijd met één klik.#Je kunt je altijd weer uitschrijven.#' snippets/surf-lead-popup.liquid

# Teksten in de templates
zet() { # bestand, jq-filter
  local f="$1"
  shift
  sed '/^\/\*/,/\*\//d' "$f" | jq "$@" > "$f.tmp" && mv "$f.tmp" "$f"
}
zet templates/index.json '
  .sections.hero.settings.heading = "Je board over je schouder,|je handen vrij."
  | .sections.zo.blocks["stap-2"].settings.tekst = "De brede band draagt het gewicht. Zo heb je je handen vrij voor je stuur of je spullen."
  | del(.sections.meer.settings.label)
  | .sections.meer.settings.heading = "Ook *kleding*|en gear"
  | .sections.meer.settings.text = "Naast de draagtas maken we shirts, truien, wax en karabijnhaken. Gaat er iets stuk, dan repareren we het."
  | del(.sections.duurzaam.settings.label)
  | .sections.duurzaam.settings.text = "Wat we doen om onze spullen lang mee te laten gaan."
  | .sections.duurzaam.blocks["punt-2"].settings.tekst = "Gaat er iets stuk, dan maken we het heel."
  | .sections.duurzaam.blocks["punt-3"].settings.tekst = "We versturen in karton en papier."
  | .sections.duurzaam.blocks["punt-4"].settings.titel = "Drie stuks afval mee"
  | .sections.duurzaam.blocks["punt-4"].settings.tekst = "Neem na het surfen drie stukjes afval mee van het strand."'
zet templates/page.duurzaamheid.json '
  .sections.hero.settings.heading = "Zo maken|we het"
  | del(.sections.duurzaam.settings.label)
  | .sections.duurzaam.settings.text = "Dit zijn de keuzes die we maken bij het ontwerpen, maken en versturen."
  | .sections.duurzaam.settings.noot = "We zijn een jong merk en hebben nog geen keurmerken. We noemen alleen wat we echt doen. Kan iets beter, dan passen we het aan en zetten we het hier."'
zet templates/page.over-ons.json '.sections.stappen.settings.text = "Zo begon Tide Tode."'
zet templates/page.herroepen.json 'del(.sections.herroepen.settings.label)'
zet templates/product.json '
  del(.sections.main.settings.label)
  | .sections.main.settings.voorraad = "Op voorraad, in 1 tot 2 werkdagen in huis"
  | .sections.aanraders.settings.heading = "Past er|goed bij"
  | .sections.faq.settings.text = "Staat je vraag er niet tussen? App of mail ons."
  | .sections.faq.blocks["qa-3"].settings.answer |= (split("Je board zit op je rug") | join("Je board hangt over je schouder"))
  | .sections["weten-kleding"].blocks["kaart-3"].settings.titel = "Stevige stof"
  | .sections["weten-kleding"].blocks["kaart-3"].settings.tekst = "Zware stof die tegen een stootje kan, ook na vaak wassen."
  | .sections["weten-gear"].blocks["kaart-3"].settings.titel = "Bewaren"
  | .sections["weten-gear"].blocks["kaart-3"].settings.tekst = "Leg je wax uit de zon, anders smelt hij."'
for f in templates/product.json templates/page.contact.json
do
  zet "$f" '.sections.faq.blocks["qa-6"].settings.answer |= (split("De draagtas is waar het begon, maar Tide Tode is een merk voor de hele weg naar zee. We maken") | join("Het begon met de draagtas. Nu maken we ook") | split("met een verhaal op de rug") | join("met een print op de rug"))'
done
zet sections/footer-group.json '.sections["surf-footer"].settings.text = "Tide Tode maakt draagtassen voor je surfboard, en kleding en gear voor op het strand. Door surfers, voor surfers."'
echo klaar
