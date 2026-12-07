# -*- coding: utf-8 -*-
"""BSSにエネルギー（波長）の変更を指示する。junkzoopy で動く（change_energy.sh から呼ぶ）。

JunkZoo の Zoo.setWavelength と同じ命令（put/beamline/wavelength_X.XXXXXA）を送り、
BSSが終わるまで待つ。dtheta1のtuneやコリメータのスキャンはしない（別: tune_dtheta1_and_colli.sh）。

  change_energy.sh 20            20 keV にする（確認の y/N あり）
  change_energy.sh -w 0.619919   波長(Å)で指定
  change_energy.sh 20 -y         確認なしで実行
  change_energy.sh 20 --wait 15  変更後に15分待つ（ZOO32XUが波長を変えたときと同じ）
  change_energy.sh 20 --wait 15 --tune
                                 変更→15分待つ→dtheta1のtuneとコリメータのスキャンまで行う
                                 （波長が実際に変わったときだけ。すでにその波長なら調整しない）
  change_energy.sh --check       今の波長を読むだけ（変更しない）
注意: BSSが止まっている・ビームがない状態で実行すると、待ち続けることがある（中断は Ctrl-C）。
"""
import argparse, sys, time, datetime

HC = 12.39842  # keV*Angstrom


def now():
    return datetime.datetime.now().strftime("%H:%M:%S")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("energy_keV", nargs="?", type=float, help="エネルギー [keV]")
    ap.add_argument("-w", "--wavelength", type=float, help="波長 [Angstrom]（energy_keVの代わり）")
    ap.add_argument("-y", "--yes", action="store_true", help="確認せず実行")
    ap.add_argument("--wait", type=float, default=0.0, help="変更後に待つ分（既定0）")
    ap.add_argument("--check", action="store_true", help="今の波長を表示するだけ")
    a = ap.parse_args()
    if not a.check and (a.energy_keV is None) == (a.wavelength is None):
        ap.error("エネルギー(keV)か -w 波長(A)のどちらか1つを指定（--check なら不要）")

    sys.path.insert(0, "/user/target/JunkZoo")
    import Zoo
    z = Zoo.Zoo()
    z.connect()
    try:
        cur = z.getWavelength()
        print("[%s] 今のBSSの波長: %.5f A (%.4f keV)" % (now(), cur, HC / cur))
        if a.check:
            return 0
        new = a.wavelength if a.wavelength else HC / a.energy_keV
        print("[%s] 変更先: %.5f A (%.4f keV)" % (now(), new, HC / new))
        if abs(cur - new) <= 0.0001:
            print("すでにこの波長です（差0.0001 A以内）。何もしません。")
            return 10  # 変更なし（change_energy.sh の --tune では調整も行わない）
        if not a.yes:
            if input("この波長にします。BSSが動きます。よいですか？ [y/N] ").strip().lower() != "y":
                print("中止しました。何も変更していません。")
                return 1
        print("[%s] 波長を設定します（BSSが終わるまで待ちます）" % now())
        z.setWavelength(new)
        got = z.getWavelength()
        print("[%s] 設定後のBSSの波長: %.5f A (%.4f keV)" % (now(), got, HC / got))
        if abs(got - new) > 0.0001:
            print("警告: 設定した波長と違います。BSSを確認してください。")
            return 2
        if a.wait > 0:
            print("[%s] %.1f 分待ちます" % (now(), a.wait))
            time.sleep(a.wait * 60)
            print("[%s] 待ち終わり" % now())
        return 0
    finally:
        z.disconnect()


if __name__ == "__main__":
    sys.exit(main())
