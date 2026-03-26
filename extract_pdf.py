#!/usr/bin/env python3
"""
Extract vocabulary from 'Vocabulaire de français.pdf' and render page images.
Outputs:
  - vocabulary.json   (categories + vocab items)
  - PageImages/page_XXX.png  (rendered pages, 2x resolution)
"""

import json
import re
import os
import fitz  # PyMuPDF

PDF_PATH = "/Users/wakkihaya/Downloads/Vocabulaire de français.pdf.pdf"
OUT_JSON = "vocabulary.json"
OUT_IMAGES_DIR = "PageImages"

# ---------------------------------------------------------------------------
# Category page map (1-indexed, inclusive ranges)
# Each category: { nameFR, nameEN, icon, pages: [start, end] }
# ---------------------------------------------------------------------------
CATEGORY_DEFS = [
    {"id": "nombres",    "nameFR": "Nombres & Rang",        "nameEN": "Numbers & Ordinals",   "icon": "123.rectangle",        "pages": (4, 4)},
    {"id": "argent",     "nameFR": "Argent",                "nameEN": "Money",                "icon": "eurosign.circle",      "pages": (4, 4)},
    {"id": "famille",    "nameFR": "La Famille",            "nameEN": "Family",               "icon": "figure.2.and.child.holdinghands", "pages": (5, 6)},
    {"id": "vetements",  "nameFR": "Les Vêtements",         "nameEN": "Clothing",             "icon": "tshirt",               "pages": (7, 30)},
    {"id": "corps",      "nameFR": "Le Corps Humain",       "nameEN": "Human Body",           "icon": "figure.stand",         "pages": (32, 37)},
    {"id": "contraires", "nameFR": "Les Contraires",        "nameEN": "Opposites",            "icon": "arrow.left.arrow.right", "pages": (38, 38)},
    {"id": "nourriture", "nameFR": "Nourriture & Cuisine",  "nameEN": "Food & Kitchen",       "icon": "fork.knife",           "pages": (39, 46)},
    {"id": "actions",    "nameFR": "Actions Quotidiennes",  "nameEN": "Daily Actions",        "icon": "list.bullet",          "pages": (47, 61)},
    {"id": "sport",      "nameFR": "Le Sport",              "nameEN": "Sports",               "icon": "figure.run",           "pages": (62, 62)},
    {"id": "passetemps", "nameFR": "Les Passe-temps",       "nameEN": "Hobbies",              "icon": "star",                 "pages": (63, 83)},
    {"id": "hygiene",    "nameFR": "Hygiène & Habillement", "nameEN": "Hygiene & Dressing",   "icon": "shower",               "pages": (84, 84)},
    {"id": "pays",       "nameFR": "Les Pays",              "nameEN": "Countries",            "icon": "globe",                "pages": (85, 92)},
    {"id": "verbes",     "nameFR": "Verbes d'Actions",      "nameEN": "Action Verbs",         "icon": "bolt",                 "pages": (93, 94)},
]

# ---------------------------------------------------------------------------
# Parse text vocabulary lines like:
#   "- Le mari = the husband"
#   "Gramme = gram"
# Returns list of {french, english}
# ---------------------------------------------------------------------------
def parse_vocab_lines(text: str) -> list[dict]:
    items = []
    seen = set()
    for line in text.split("\n"):
        line = line.strip().lstrip("- ").strip()
        if "=" not in line:
            continue
        # Skip pure header lines (short, no word chars after =)
        parts = line.split("=", 1)
        french = parts[0].strip().rstrip("–-").strip()
        english = parts[1].strip()
        if not french or not english:
            continue
        # Skip if it looks like a category header (very short with no spaces)
        key = french.lower()
        if key in seen:
            continue
        seen.add(key)
        items.append({"french": french, "english": english})
    return items

# ---------------------------------------------------------------------------
# Main extraction
# ---------------------------------------------------------------------------
def extract():
    os.makedirs(OUT_IMAGES_DIR, exist_ok=True)
    doc = fitz.open(PDF_PATH)

    # Build page → text map
    page_texts = {}
    for i, page in enumerate(doc):
        t = page.get_text().strip()
        if t:
            page_texts[i + 1] = t  # 1-indexed

    categories = []

    for cat_def in CATEGORY_DEFS:
        cat_id = cat_def["id"]
        start_p, end_p = cat_def["pages"]
        items = []
        image_page_names = []
        item_counter = 0

        for page_num in range(start_p, end_p + 1):
            page_image_name = f"page_{page_num:03d}.jpg"
            page_image_path = os.path.join(OUT_IMAGES_DIR, page_image_name)

            # Render page to image (always, for image cards)
            page = doc[page_num - 1]
            mat = fitz.Matrix(2, 2)  # 2x zoom → ~144 dpi
            clip = page.rect
            pix = page.get_pixmap(matrix=mat, clip=clip)
            pix.save(page_image_path)

            text = page_texts.get(page_num, "")

            if cat_id == "nombres" and page_num == 4:
                # Rang section only
                rang_block = ""
                in_rang = False
                for line in text.split("\n"):
                    if "Rang" in line:
                        in_rang = True
                    if in_rang and "Money" in line:
                        break
                    if in_rang:
                        rang_block += line + "\n"
                for v in parse_vocab_lines(rang_block):
                    item_counter += 1
                    items.append({
                        "id": f"{cat_id}_{item_counter:04d}",
                        "french": v["french"],
                        "english": v["english"],
                        "imageName": None
                    })

            elif cat_id == "argent" and page_num == 4:
                # Money section only
                money_block = ""
                in_money = False
                for line in text.split("\n"):
                    if "Money" in line:
                        in_money = True
                    if in_money:
                        money_block += line + "\n"
                for v in parse_vocab_lines(money_block):
                    item_counter += 1
                    items.append({
                        "id": f"{cat_id}_{item_counter:04d}",
                        "french": v["french"],
                        "english": v["english"],
                        "imageName": None
                    })

            elif text and len(text) > 30:
                # Has real text vocab
                for v in parse_vocab_lines(text):
                    item_counter += 1
                    items.append({
                        "id": f"{cat_id}_{item_counter:04d}",
                        "french": v["french"],
                        "english": v["english"],
                        "imageName": None
                    })
                # If page also has a large image alongside text, add an image card
                page_obj = doc[page_num - 1]
                imgs = page_obj.get_images()
                if imgs:
                    # Check if image is large (likely a vocab illustration, not decoration)
                    for img in imgs:
                        xref = img[0]
                        pix_img = fitz.Pixmap(doc, xref)
                        if pix_img.width > 300 and pix_img.height > 300:
                            item_counter += 1
                            items.append({
                                "id": f"{cat_id}_{item_counter:04d}",
                                "french": "",
                                "english": "",
                                "imageName": page_image_name
                            })
                            break
                        pix_img = None
            else:
                # Image-only page → image card
                item_counter += 1
                items.append({
                    "id": f"{cat_id}_{item_counter:04d}",
                    "french": "",
                    "english": "",
                    "imageName": page_image_name
                })

        categories.append({
            "id": cat_id,
            "nameFR": cat_def["nameFR"],
            "nameEN": cat_def["nameEN"],
            "icon": cat_def["icon"],
            "items": items
        })
        print(f"  {cat_def['nameFR']}: {len(items)} items (pages {start_p}–{end_p})")

    doc.close()

    with open(OUT_JSON, "w", encoding="utf-8") as f:
        json.dump({"categories": categories}, f, ensure_ascii=False, indent=2)

    print(f"\nDone. Written {OUT_JSON} + images to {OUT_IMAGES_DIR}/")

if __name__ == "__main__":
    extract()
