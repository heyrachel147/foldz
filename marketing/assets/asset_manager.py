#!/usr/bin/env python3
"""
Foldz Asset & Post Tracker
Location: /Volumes/JC/projects/Apps/foldz/marketing/assets/asset_manager.py

Usage:
    python3 asset_manager.py add-asset  --id foldz_2026-08-20_img-test_001 --file test.jpg --track hook-A --type image
    python3 asset_manager.py list-assets --status incoming
    python3 asset_manager.py add-post    --post-id post_f3_001 --platform instagram --asset-ids foldz_2026-08-20_img-test_001 --idea P-001
    python3 asset_manager.py update-post --post-id post_f3_001 --views 1234 --likes 89
    python3 asset_manager.py log-test   --test-id test_hook_001 --type hook --description "A vs B hook test"
"""

import sqlite3, argparse, sys, os, shutil
from datetime import date

DB = "/Volumes/JC/projects/Apps/foldz/marketing/assets/foldz_asset_tracker.db"
ASSET_BASE = "/Volumes/JC/projects/Apps/foldz/marketing/assets"

def get_conn():
    return sqlite3.connect(DB)

# ── ASSET COMMANDS ───────────────────────────────────────────────────────────

def cmd_add_asset(args):
    """Move file to incoming/ and log to DB"""
    src = args.file
    if not os.path.exists(src):
        print(f"❌ File not found: {src}"); return 1

    # Determine destination
    subfolder = args.track or "incoming"
    today = date.today().isoformat()
    dest_dir = os.path.join(ASSET_BASE, "tests", subfolder) if subfolder not in ("incoming","approved","rejected") else os.path.join(ASSET_BASE, subfolder)
    os.makedirs(dest_dir, exist_ok=True)

    ext = os.path.splitext(args.file)[1]
    dest_name = f"{args.id}{ext}"
    dest = os.path.join(dest_dir, dest_name)

    shutil.copy2(src, dest)

    conn = get_conn()
    conn.execute("""
        INSERT OR REPLACE INTO assets (asset_id, filename, filepath, test_track, test_type, source, upload_date, status, notes)
        VALUES (?, ?, ?, ?, ?, ?, ?, 'incoming', ?)
    """, (args.id, dest_name, dest, args.track, args.type, args.source or 'chatgpt', today, args.notes))
    conn.commit()
    conn.close()
    print(f"✅ Added {args.id} → {dest}")
    return 0

def cmd_list_assets(args):
    conn = get_conn()
    query = "SELECT asset_id, filename, test_track, test_type, status, upload_date FROM assets WHERE 1=1"
    params = []
    if args.status:
        query += " AND status = ?"
        params.append(args.status)
    if args.track:
        query += " AND test_track = ?"
        params.append(args.track)
    query += " ORDER BY upload_date DESC, asset_id DESC"
    if args.limit:
        query += f" LIMIT {args.limit}"

    for row in conn.execute(query, params):
        print(f"[{row[3]:<8}] {row[0]} | {row[1]} | track:{row[2]} | {row[4]} | {row[5]}")
    conn.close()
    return 0

def cmd_update_asset(args):
    conn = get_conn()
    conn.execute(f"UPDATE assets SET status = ? WHERE asset_id = ?", (args.status, args.id))
    if conn.rowcount == 0:
        print(f"❌ No asset found: {args.id}"); conn.close(); return 1
    conn.commit()
    conn.close()
    print(f"✅ {args.id} → {args.status}")
    return 0

# ── POST COMMANDS ─────────────────────────────────────────────────────────────

def cmd_add_post(args):
    conn = get_conn()
    conn.execute("""
        INSERT OR REPLACE INTO posts (post_id, platform, asset_ids, caption_file, hook_type, idea_id, scheduled_at, status, notes)
        VALUES (?, ?, ?, ?, ?, ?, ?, 'draft', ?)
    """, (args.post_id, args.platform, args.asset_ids, args.caption, args.hook, args.idea, args.scheduled, args.notes))
    conn.commit()
    conn.close()
    print(f"✅ Added post {args.post_id} ({args.platform})")
    return 0

def cmd_update_post(args):
    conn = get_conn()
    fields = []
    vals = []
    for col in ['views','likes','saves','shares','comments','profile_visits','status','posted_at','scheduled_at']:
        val = getattr(args, col, None)
        if val is not None:
            fields.append(f"{col} = ?")
            vals.append(val)
    if not fields:
        print("❌ No fields to update"); return 1
    vals.append(args.post_id)
    conn.execute(f"UPDATE posts SET {', '.join(fields)} WHERE post_id = ?", vals)
    if conn.rowcount == 0:
        print(f"❌ No post found: {args.post_id}"); conn.close(); return 1
    conn.commit()
    conn.close()
    print(f"✅ Updated {args.post_id}")
    return 0

def cmd_list_posts(args):
    conn = get_conn()
    query = "SELECT post_id, platform, hook_type, idea_id, status, posted_at, views, likes FROM posts WHERE 1=1"
    params = []
    if args.platform:
        query += " AND platform = ?"; params.append(args.platform)
    if args.status:
        query += " AND status = ?"; params.append(args.status)
    query += " ORDER BY posted_at DESC NULLS LAST, scheduled_at DESC"
    for row in conn.execute(query, params):
        print(f"[{row[4]:<10}] {row[0]} | {row[1]} | hook:{row[2]} | idea:{row[3]} | posted:{row[5]} | {row[6]}v {row[7]}l")
    conn.close()
    return 0

# ── TEST COMMANDS ─────────────────────────────────────────────────────────────

def cmd_log_test(args):
    conn = get_conn()
    conn.execute("""
        INSERT OR REPLACE INTO tests (test_id, test_type, description, status)
        VALUES (?, ?, ?, 'active')
    """, (args.test_id, args.type, args.description))
    conn.commit()
    conn.close()
    print(f"✅ Test {args.test_id} logged")
    return 0

def cmd_set_winner(args):
    conn = get_conn()
    conn.execute("UPDATE tests SET winner_asset_id = ?, status = 'completed' WHERE test_id = ?",
                 (args.asset_id, args.test_id))
    if conn.rowcount == 0:
        print(f"❌ No test found: {args.test_id}"); conn.close(); return 1
    conn.commit()
    conn.close()
    print(f"✅ {args.test_id} winner → {args.asset_id}")
    return 0

# ── MAIN ──────────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Foldz Asset & Post Tracker")
    sub = parser.add_subparsers()

    p = sub.add_parser("add-asset")
    p.add_argument("--id"); p.add_argument("--file"); p.add_argument("--track"); p.add_argument("--type"); p.add_argument("--source"); p.add_argument("--notes")
    p.set_defaults(func=cmd_add_asset)

    p = sub.add_parser("list-assets")
    p.add_argument("--status"); p.add_argument("--track"); p.add_argument("--limit", type=int)
    p.set_defaults(func=cmd_list_assets)

    p = sub.add_parser("update-asset")
    p.add_argument("--id"); p.add_argument("--status")
    p.set_defaults(func=cmd_update_asset)

    p = sub.add_parser("add-post")
    p.add_argument("--post-id"); p.add_argument("--platform"); p.add_argument("--asset-ids"); p.add_argument("--caption"); p.add_argument("--hook"); p.add_argument("--idea"); p.add_argument("--scheduled"); p.add_argument("--notes")
    p.set_defaults(func=cmd_add_post)

    p = sub.add_parser("update-post")
    p.add_argument("--post-id")
    p.add_argument("--views", type=int); p.add_argument("--likes", type=int); p.add_argument("--saves", type=int)
    p.add_argument("--shares", type=int); p.add_argument("--comments", type=int); p.add_argument("--profile-visits", type=int)
    p.add_argument("--status"); p.add_argument("--posted-at"); p.add_argument("--scheduled-at")
    p.set_defaults(func=cmd_update_post)

    p = sub.add_parser("list-posts")
    p.add_argument("--platform"); p.add_argument("--status")
    p.set_defaults(func=cmd_list_posts)

    p = sub.add_parser("log-test")
    p.add_argument("--test-id"); p.add_argument("--type"); p.add_argument("--description")
    p.set_defaults(func=cmd_log_test)

    p = sub.add_parser("set-winner")
    p.add_argument("--test-id"); p.add_argument("--asset-id")
    p.set_defaults(func=cmd_set_winner)

    args = parser.parse_args()
    if hasattr(args, "func"):
        sys.exit(args.func(args))
    else:
        parser.print_help()
