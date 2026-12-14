"""Run real game processes in disposable working directories."""
import json
import os
import re
import sqlite3
import subprocess
import tempfile
import unittest
from contextlib import closing
from pathlib import Path

try:
    import pexpect
    from rich.cells import cell_len
except ImportError:
    pexpect = None

ROOT = Path(__file__).resolve().parents[1]
APP = ROOT / "gridfall-2.0.sh"
BASE = ("de", "en", "th", "mk")
LANGS = BASE + tuple(sorted({p.stem for p in (ROOT / "locales").glob("*.json")} - set(BASE)))
TABLES = ("weeks", "prices", "ledger", "events")

class Fixture(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.cwd = Path(tmp.name)
        self.db = self.cwd / "economy.db"
        self.env = dict(os.environ, TERM="xterm-256color", COLORTERM="truecolor")
        for key in ("NO_COLOR","GRIDFALL_LANG","GRIDFALL_PLAIN"):
            self.env.pop(key,None)

    def play(self, *args, fail=False):
        p = subprocess.run(["bash",APP,*map(str,args)],cwd=self.cwd,env=self.env,
                           text=True,capture_output=True,timeout=60)
        self.assertEqual(p.returncode!=0,fail,p.stderr)
        return p.stderr if fail else p.stdout

    def sql(self, query, params=()):
        with closing(sqlite3.connect(self.db)) as c:
            with c:
                return c.execute(query,params).fetchall()

    def snapshot(self, game=1):
        return [[r[1:] for r in self.sql(
            f"SELECT * FROM {table} WHERE game=? ORDER BY week,rowid",(game,))]
                for table in TABLES]

class Game(Fixture):
    def test_replay_and_ledger(self):
        self.play("--seed",42,"-t104")
        self.play("--lang","th","--new","-s42","-t39")
        self.play("--lang=mk","--turns=65")
        self.assertEqual(self.snapshot(1),self.snapshot(2))
        weeks,prices,ledger,events=self.snapshot()
        self.assertEqual(len(weeks),105)
        self.assertEqual(len(prices),len(weeks))
        self.assertEqual({x[0] for x in events},set(range(105)))
        amounts=[0]*3
        for w in weeks:
            for week,_,*legs in ledger:
                if week==w[0]: amounts=[a+b for a,b in zip(amounts,legs)]
            self.assertEqual(w[1:4],tuple(amounts))
        self.assertEqual(self.sql("PRAGMA integrity_check"),[("ok",)])
        self.assertFalse(self.sql("PRAGMA foreign_key_check"))

    def test_rollback_reset_and_load(self):
        self.play("-s42","-t5")
        before=self.snapshot()
        self.sql("CREATE TRIGGER fail BEFORE INSERT ON ledger BEGIN SELECT RAISE(ABORT,'test'); END")
        self.play("-t3",fail=True)
        self.play("--reset","-t0",fail=True)
        self.assertEqual(self.snapshot(),before)
        self.sql("DROP TRIGGER fail")
        self.play("-n","-t0")
        self.play("-r","-t0")
        self.assertEqual(self.snapshot(),before)
        self.assertEqual(self.sql("SELECT id FROM campaigns ORDER BY id"),[(1,),(3,)])
        self.assertIn("week=5",self.play("--load",1,"-t0"))

    def test_help_and_bad_arguments(self):
        for code in LANGS:
            catalog=json.loads((ROOT/"locales"/(code+".json")).read_text("utf8"))
            self.assertIn(catalog["cliReset"],self.play("--help","--lang",code))
        for args in (("-i","zz"),("-s0",),("-t-1",),("--turns","5.5"),("--load",1,"--new")):
            self.play(*args,fail=True)
        self.assertFalse(self.db.exists())
        self.sql("CREATE TABLE other(v)")
        contents=self.db.read_bytes()
        self.play("--reset","-t0",fail=True)
        self.assertEqual(self.db.read_bytes(),contents)

@unittest.skipUnless(pexpect,"Install python3-pexpect and python3-rich for terminal tests")
class Terminal(Fixture):
    def open(self, *args, size=(42,128), plain=False):
        env=dict(self.env,GRIDFALL_PLAIN=str(int(plain)))
        self.p=pexpect.spawn("bash", [str(APP),*args],cwd=str(self.cwd),env=env,
                             dimensions=size,encoding="utf8",timeout=10)
        self.p.delaybeforesend=.005
        self.plain=plain
        self.addCleanup(self.p.close,force=True)
        return self.frame()

    def frame(self,key=""):
        if key:self.p.send(key)
        self.p.expect_exact("\033[J")
        body=re.sub(r"\x1b\[[0-9;?]*[A-Za-z]|\x1b\(B","",self.p.before).replace("\r","")
        rows,cols=self.p.getwinsize()
        self.assertLess(len(body.splitlines()),rows,body)
        self.assertLess(max(map(cell_len,body.splitlines())),cols,body)
        if rows>=24 and cols>=80:self.assertEqual("╭" in body,not self.plain,body[:200])
        self.assertNotIn("[/]",body)
        return body

    def stop(self):
        self.p.send("q")
        self.p.expect(pexpect.EOF)
        self.p.close()
        self.assertEqual(self.p.exitstatus,0)

    def test_switch_and_preview(self):
        self.play("-s42","-t48")
        before=self.snapshot()
        for plain in (False,True):
            text=self.open("-ide",plain=plain)
            self.assertIn("PLANVERGLEICH",text)
            self.assertIn("STAUBFRONT",text)
            self.assertIn("DUST FRONT",self.frame("p"))
            self.frame("s")
            for i,code in enumerate(LANGS,1):
                catalog=json.loads((ROOT/"locales"/(code+".json")).read_text("utf8"))
                self.frame("i")
                f=self.frame(str(i))
                self.assertIn(catalog["dustTitle"],f)
                self.assertIn("-40.00 MWh",f)
                for key in "ep?jk2341,.\rdddd\r": self.frame(key)
            self.assertEqual(before,self.snapshot())
            self.play("--reset","-t0",fail=True)
            self.stop()

    def test_small_resize_and_confirm(self):
        self.open("-ns42","--lang=mk",size=(24,80))
        for key in "pkej?\rdlctv\r":self.frame(key)
        self.p.setwinsize(46,134)
        self.assertIn("СПОРЕДБА",self.frame())
        self.p.setwinsize(18,60)
        self.assertIn("80×24",self.frame())
        self.p.setwinsize(24,80)
        self.frame()
        self.frame("\r")
        self.assertEqual(self.sql("SELECT max(week) FROM weeks"),[(1,)])
        self.stop()

    def test_window_request_and_policies(self):
        self.open("-ns33000", "--lang", "en", "--large", size=(24,80))
        self.assertIn("\033[8;43;128t",self.p.before)
        self.p.setwinsize(43,128)
        self.assertIn("AI BOOM",self.frame())
        for key,values in (("t",["5%","15%","25%","35%"]),
                           ("c",["0/3","1/3","2/3","3/3"]),
                           ("v",["0%","25%","50%","75%","100%"]),
                           ("l",["40%","60%","80%","100%","120%"])):
            f=self.frame(key)
            rows=re.findall(r"^│ [ >] +(\d+(?:%|/3)) +[-+]\d",f,re.M)
            self.assertEqual(rows,values)
        self.stop()
        self.assertIn("\033[8;24;80t",self.p.before)
        self.assertEqual(self.sql("SELECT max(week) FROM weeks"),[(0,)])

    def test_game_over_and_history(self):
        for keys,status in (("vv","INSOLVENT"),("llcccg","TAKEOVER"),("cc","OFFLINE")):
            self.open("-ns42","-ien",size=(24,80))
            for key in keys:self.frame(key)
            for _ in range(60):
                f=self.frame("\r")
                if "Final balance" in f:break
            self.assertIn("Final balance",f)
            self.assertEqual(self.sql("SELECT status FROM weeks ORDER BY game DESC,week DESC LIMIT 1"),[(status,)])
            for key in "kej\r":self.frame(key)
            self.stop()

    def test_all_macro_events(self):
        for i,seed in enumerate([42,25000,29000,33000,36000,40000,43000],1):
            self.open("-n","-s"+str(seed),"-ien")
            self.frame("d")
            self.frame("l")
            self.frame("t")
            f=self.frame("\r")
            line=next(x for x in f.splitlines() if re.match(r"^│ PFh\s+\d",x))
            pfh=float(line.split()[5])
            self.frame("\r")
            self.stop()
            self.assertEqual(self.sql("SELECT pfh FROM prices WHERE game=? AND week=1",(i,))[0][0],pfh)

if __name__=="__main__":
    unittest.main(verbosity=2)
