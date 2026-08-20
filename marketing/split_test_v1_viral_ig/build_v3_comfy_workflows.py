#!/usr/bin/env python3
"""Build v3-matched ComfyUI JSON workflows for the missing slides.

For each slide: 8 variants with seeds (12345, 20264, 28183, 36102, 44021, 51940, 59859, 67778).
Reuses the v1 prompt template structure (Juggernaut XL v9, 832x1216, euler_ancestral, CFG 7).

v3 prompts are matched to the new long-form caption beats in 10_chatgpt_prompts_v3.md.

Output: comfy_body_v3_match/foldz_<arm>_s<NN>_<slug>_v3_v<NN>_s<seed>.json
"""
import json, os

# Juggernaut XL v9, 832x1216 portrait, MPS-friendly batch=1
# Same as v1 batch: 30 steps, CFG 7, euler_ancestral, normal scheduler, denoise 1.0

PROMPTS = {
    # ARM A — missing s06, s07, s08, s09
    "A_s06_sick_day_fund": (
        "Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten side lighting.\n"
        "A single kraft paper envelope labeled 'sick-day fund' in black marker, sitting on a wooden kitchen counter.\n"
        "A small pharmacy receipt is tucked into the envelope flap, and a folded $50 bill peeks out.\n"
        "In the soft background: the blurred shape of a children's medicine bottle.\n"
        "Shallow depth of field on the envelope label.\n"
        "Earthy palette: kraft brown, black marker, soft white receipt, warm wood. iPhone grain.\n"
        "NO studio, NO ring light, NO plastic, NO people, NO faces, NO text overlay.\n"
        "Leave top third of frame visually clean for sticker overlay."
    ),
    "A_s07_what_was_that": (
        "Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten side lighting.\n"
        "Close-up of a kraft paper envelope, centered, with 'what was that' handwritten\n"
        "in slightly rougher black marker than the others (it's the improvised one).\n"
        "A small folded receipt with '$14' barely visible peeks out of the envelope flap at an angle.\n"
        "Shallow depth of field on the label. The envelope is the hero.\n"
        "Earthy palette: kraft brown, black marker, cream receipt, soft tan. iPhone grain.\n"
        "NO studio, NO ring light, NO plastic, NO people, NO faces, NO text overlay.\n"
        "Leave top third of frame visually clean for sticker overlay."
    ),
    "A_s08_reveal_all_seven": (
        "Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten kitchen counter.\n"
        "Seven small kraft paper envelopes arranged in a neat row at the back of a wooden counter,\n"
        "each labeled in black marker (groceries, sitter, gas, kid activities, school randoms, sick-day fund, what was that).\n"
        "In the foreground, slightly out of focus: a woman's hand (NO face) holding an iPhone with the Foldz app visible on the screen.\n"
        "A sage green ceramic mug to the side. Shallow DOF on the envelopes.\n"
        "Earthy palette: kraft brown, sage green, warm screen glow, cream. iPhone grain.\n"
        "NO studio, NO ring light, NO plastic, NO people, NO faces, NO text overlay.\n"
        "Leave top third of frame visually clean for sticker overlay."
    ),
    # ARM B — missing s01 hook, s03 sitter, s05 sick-day, s06 party, s07 reveal, s08 CTA
    # B1 (hook) needs an image. B3, B5, B6 are PIL typography — skip ComfyUI.
    # B7 (reveal) needs an image. B8 CTA is PIL.
    "B_s01_hook_template_gap": (
        "Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten overhead lighting.\n"
        "A printed budget template page on a wooden counter, with four column headers\n"
        "(rent, groceries, transport, savings) crossed out with a red pen.\n"
        "In the margin, handwritten in black marker: 'flu week $380, last feb.'\n"
        "A red pen rests across the page. A coffee mug with cold coffee in soft background focus.\n"
        "Shallow DOF on the handwritten margin note.\n"
        "Earthy palette: cream paper, red pen, black marker, warm wood. Natural iPhone grain.\n"
        "NO studio, NO ring light, NO plastic, NO people, NO faces, NO text overlay.\n"
        "Leave middle-bottom of frame visually clean for sticker overlay."
    ),
    "B_s07_pivot_phone_in_hand": (
        "Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten kitchen counter.\n"
        "Close-up of a woman's hand (NO face) holding an iPhone in portrait orientation,\n"
        "the Foldz app visible on screen showing envelope categories.\n"
        "Sage green ceramic mug beside the phone, a kraft envelope in soft background.\n"
        "Shallow DOF on the phone screen.\n"
        "Earthy palette: warm screen glow, sage green, kraft brown, cream.\n"
        "Natural iPhone grain. NO studio, NO ring light, NO plastic, NO people, NO faces.\n"
        "Leave top third of frame visually clean for sticker overlay."
    ),
    # ARM C — all 9 missing. C1 hook + C2 cash friction need ChatGPT/ComfyUI images.
    # C3-C8 are simctl captures. C9 is PIL.
    "C_s01_hook_drawer_vs_phone": (
        "Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten lighting.\n"
        "Split composition on a wooden kitchen counter. Left half: a kraft paper envelope\n"
        "(older, slightly worn) with a handwritten label in cursive. Right half: a woman's hand\n"
        "(NO face) holding an iPhone in portrait orientation, screen glowing warm.\n"
        "The two are about 8 inches apart on the same counter. A sage green ceramic mug between them.\n"
        "Shallow depth of field across both.\n"
        "Earthy palette: kraft brown, warm screen glow, sage green, cream, warm wood.\n"
        "Natural iPhone grain. NO studio, NO ring light, NO plastic, NO people, NO faces, NO text overlay.\n"
        "Leave middle of frame visually clean for sticker overlay."
    ),
    "C_s02_cash_friction_20_dollar": (
        "Photorealistic iPhone documentary photo, 4:5 portrait, warm tungsten side lighting.\n"
        "A folded $20 bill sits in sharp focus in the foreground on a wooden counter.\n"
        "Behind it, in soft focus: a credit card resting on the counter.\n"
        "A sage mug and a kraft envelope in further background blur.\n"
        "Shallow depth of field on the $20 bill.\n"
        "Earthy palette: cash green, kraft brown, sage green, warm wood.\n"
        "Natural iPhone grain. NO studio, NO ring light, NO plastic, NO people, NO faces.\n"
        "Leave top third of frame visually clean for sticker overlay."
    ),
}

NEGATIVE = (
    "stock photo, studio, ring light, plastic, AI-looking, clean white background, "
    "text, letters, logos, watermark, people, faces, hands (where not requested), blurry, "
    "oversaturated, coordinated color scheme, matching outfits, perfect symmetry, "
    "professional photography, stock photo smile, catalog polish"
)

SEEDS = [12345, 20264, 28183, 36102, 44021, 51940, 59859, 67778]


def build_workflow(slug, prompt_text, seed):
    return {
        "3": {
            "class_type": "KSampler",
            "inputs": {
                "seed": seed,
                "steps": 30,
                "cfg": 7,
                "sampler_name": "euler_ancestral",
                "scheduler": "normal",
                "denoise": 1.0,
                "model": ["4", 0],
                "positive": ["6", 0],
                "negative": ["7", 0],
                "latent_image": ["5", 0],
            },
        },
        "4": {
            "class_type": "CheckpointLoaderSimple",
            "inputs": {"ckpt_name": "juggernaut_xl_v9.safetensors"},
        },
        "5": {
            "class_type": "EmptyLatentImage",
            "inputs": {"width": 832, "height": 1216, "batch_size": 1},
        },
        "6": {
            "class_type": "CLIPTextEncode",
            "inputs": {"text": prompt_text, "clip": ["4", 1]},
        },
        "7": {
            "class_type": "CLIPTextEncode",
            "inputs": {"text": NEGATIVE, "clip": ["4", 1]},
        },
        "8": {
            "class_type": "VAEDecode",
            "inputs": {"samples": ["3", 0], "vae": ["4", 2]},
        },
        "9": {
            "class_type": "SaveImage",
            "inputs": {
                "filename_prefix": f"foldz_{slug}_v3_v{SEEDS.index(seed)+1:02d}_s{seed}",
                "images": ["8", 0],
            },
        },
    }


def main():
    out_dir = "/Volumes/JC/projects/Apps/foldz/marketing/split_test_v1_viral_ig/comfy_body_v3_match"
    os.makedirs(out_dir, exist_ok=True)
    n = 0
    for slug, prompt in PROMPTS.items():
        for v_idx, seed in enumerate(SEEDS, start=1):
            wf = build_workflow(slug, prompt, seed)
            fname = f"foldz_{slug}_v3_v{v_idx:02d}_s{seed}.json"
            fpath = os.path.join(out_dir, fname)
            with open(fpath, "w") as f:
                json.dump(wf, f, indent=2)
            n += 1
    print(f"Built {n} workflow JSONs in {out_dir}")
    print(f"Slides queued: {len(PROMPTS)}")
    print(f"Variants per slide: {len(SEEDS)}")
    # Total expected runtime
    sec_per_img = 175  # from prior batch log
    total_sec = n * sec_per_img
    print(f"Estimated runtime: {total_sec/60:.0f} min ({n} images × {sec_per_img}s)")


if __name__ == "__main__":
    main()
