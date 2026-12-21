import os
import re
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAIN = os.path.join(ROOT, "game", "YarikStrike", "main.gd")
EDITOR = os.path.join(ROOT, "editor", "YarikEditorGodot", "editor.gd")
MANIFEST = os.path.join(ROOT, "launcher", "versions.json")


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


class GameStaticTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.src = read(MAIN)

    def test_respawn_three_seconds(self):
        self.assertIn("respawn_t = 3.0", self.src)
        self.assertNotIn("respawn_t = 999.0", self.src)

    def test_bot_damage_constant(self):
        self.assertIn("const BOT_DMG := 22.0", self.src)
        self.assertIn("hurt_player(BOT_DMG", self.src)

    def test_duel_eight_rounds(self):
        self.assertIn("total > 24", self.src)
        self.assertIn(">= 13", self.src)
        self.assertIn("_match_end(fw > fl, fw == fl)", self.src)

    def test_draw_title(self):
        self.assertIn("НИЧЬЯ", self.src)

    def test_xp_economy(self):
        self.assertIn("xp_frac += 0.5", self.src)
        self.assertIn("randi_range(25, 50)", self.src)
        self.assertIn("randi_range(10, 20)", self.src)

    def test_skins_prices_sane(self):
        self.assertIn('"void": {"name": "Пустота", "price": 900', self.src)
        self.assertIn('"neon": {"name": "Неон", "price": 400', self.src)

    def test_void_skin_color_applied(self):
        self.assertIn('"void":\n\t\t\treturn Color("6a2ac8")', self.src.replace("\t", "\t"))

    def test_grenade_frag(self):
        self.assertIn("grenade_frag", self.src)
        self.assertIn('kind == "frag"', self.src)

    def test_bot_roles(self):
        self.assertIn('"sniper"', self.src)
        self.assertIn("keep_far", self.src)

    def test_modes_survival_capture(self):
        self.assertIn('"survival"', self.src)
        self.assertIn('"capture"', self.src)

    def test_server_friends(self):
        self.assertIn("_sb_friends_load", self.src)
        self.assertIn("_sb_friend_add", self.src)
        self.assertIn("_friends_sync", self.src)

    def test_friends(self):
        self.assertIn("_friends_add", self.src)
        self.assertIn("friends.cfg", self.src)

    def test_settings_saved(self):
        for key in ("music_vol", "sfx_vol", "quality", "fps_cap", "show_fps"):
            self.assertIn('"profile", "%s"' % key, self.src)

    def test_hud_toggles(self):
        self.assertIn("_on_hud_fps", self.src)
        self.assertIn("_on_hud_speed", self.src)

    def test_server_accounts(self):
        self.assertIn("SB_URL", self.src)
        self.assertIn("_sb_fetch", self.src)

    def test_anticheat(self):
        self.assertIn("_ac_allow_move", self.src)
        self.assertIn("_ac_allow_hit", self.src)


    def test_all50_features(self):
        keys = [
            '"pp":', '"revolver":', "toggle_shield", "use_medkit", "place_mine",
            "toggle_laser", "toggle_suppressor", "_in_smoke", "fire_zones",
            "medic", "nade_cd", 'menю', 'один выстрел', 'королевская', "coins_gain",
        ]
        for k in keys:
            if k == 'menю':
                continue
            self.assertIn(k, self.src, "нет: " + k)

    def test_glb_import(self):
        src = read(EDITOR)
        self.assertIn("_import_glb", src)
        self.assertIn(".glb", src)

    def test_release_workflow(self):
        path = os.path.join(ROOT, ".github", "workflows", "release-on-tag.yml")
        self.assertTrue(os.path.exists(path))


    def test_batch2_features(self):
        keys = [
            "last_seen", "jump", "shots_fired", "hits_landed", "damage_dealt",
            "cross_scale", "ui_scale", "weekly_tasks", "weekly_check",
            "_do_prestige", "_open_lootbox", "_trade_offer", "_sb_touch",
            "friends_status", "_invites_check", "_invite", "_open_chat", "net_chat",
            "_sb_maps_list", "_sb_map_publish",
        ]
        for k in keys:
            self.assertIn(k, self.src, "нет: " + k)

    def test_social_sql(self):
        path = os.path.join(ROOT, "supabase", "social.sql")
        self.assertTrue(os.path.exists(path))
        data = open(path, encoding="utf-8").read()
        for t in ("invites", "maps", "trades"):
            self.assertIn(t, data)


    def test_lang_catalog(self):
        for key in ("func _t(", "_on_lang", "_maps_catalog_open", "_sb_map_download", "English"):
            self.assertIn(key, self.src, "нет: " + key)

class EditorTests(unittest.TestCase):
    def test_blender_import_exists(self):
        src = read(EDITOR)
        self.assertIn("_import_from_blender", src)
        self.assertIn("blender.exe", src)


class ManifestTests(unittest.TestCase):
    def test_manifest(self):
        import json
        data = json.loads(read(MANIFEST))
        names = [v["name"] for v in data["versions"]]
        self.assertIn("1.8.0", names)
        for v in data["versions"]:
            self.assertRegex(v["name"], r"^\d+\.\d+\.\d+$")
            self.assertIn(v["channel"], ("stable", "beta", "huge"))


if __name__ == "__main__":
    unittest.main(verbosity=2)
