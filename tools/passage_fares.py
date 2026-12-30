"""Compare passage choices for the design note 一扇舷窗. No game or save access."""
from argparse import ArgumentParser
from dataclasses import dataclass


@dataclass(frozen=True)
class Fares:
    bunk: int = 8
    cabin: int = 24
    second_berth: int = 8
    freight: int = 5
    own: int = 6
    extra_food: int = 4
    case: int = 4
    fit: int = 72

    def leg(self, people, crates):
        if people not in (1, 2) or crates not in (0, 1, 2):
            raise ValueError("The comparison uses one or two people and up to two dry crates.")
        shipping = crates * self.freight
        sailing = self.own + (people - 1) * self.extra_food
        return {
            "通铺": self.bunk * people + shipping,
            "上舱": self.cabin + self.second_berth * (people - 1) + shipping,
            "敞船": sailing + crates * self.case,
            "干舱": sailing,
        }


def payback(fit, alternative, sailing):
    """First complete leg whose cumulative spend covers the fixed investment."""
    saving = alternative - sailing
    if saving <= 0:
        return None
    return (fit + saving - 1) // saving


def compare(prices):
    print("每程支出（文）                      干舱累计支出首次不高于对照（程）")
    print("人数  箱数   通铺  上舱  敞船  干舱      通铺  上舱  敞船")
    for people in (1, 2):
        for crates in (0, 1, 2):
            costs = prices.leg(people, crates)
            dry = costs["干舱"]
            turns = []
            for kind in ("通铺", "上舱", "敞船"):
                other = costs[kind]
                n = payback(prices.fit, other, dry)
                if n is None:
                    assert other <= dry
                else:
                    assert prices.fit + n * dry <= n * other
                    assert prices.fit + (n - 1) * dry > (n - 1) * other
                turns.append(n if n is not None else "-")
            print(f"{people:3} {crates:5} " + "".join(f"{v:6}" for v in costs.values())
                  + "    " + "".join(f"{v:>6}" for v in turns))
    loaded, empty = prices.leg(1, 2), prices.leg(1, 0)
    print("单人去时带两箱，返程空手，每次往返的支出（文）")
    print("  ".join(f"{key} {loaded[key] + empty[key]}" for key in loaded))
    print("干舱另付一次改造费", prices.fit, "文。- 表示仅靠省钱无法回本。")
    print("不折算时间、修炼、舒适度和临时改道的价值。")


if __name__ == "__main__":
    defaults = Fares()
    parser = ArgumentParser(description=__doc__)
    for name, value in vars(defaults).items():
        parser.add_argument("--" + name.replace("_", "-"), type=int, default=value)
    opts = vars(parser.parse_args())
    if min(opts.values()) < 0 or opts["fit"] == 0:
        parser.error("Use nonnegative costs and a positive refit price.")
    compare(Fares(**opts))
