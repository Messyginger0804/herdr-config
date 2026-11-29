// Cycle focus through the current tab's panes: key "panecycle.next" / "panecycle.prev".
import { View, div } from "gpui-kit";
import { run, panes, focused, nextCommand } from "herdr";

export default class PaneCycle extends View {
  init(_props, cx) {
    cx.spawn(async (cx) => {
      for (;;) {
        const c = await nextCommand();
        if (c !== "next" && c !== "prev") continue;
        const f = focused();
        if (!f) continue;
        const list = panes().filter((p) => p.tab === f.tab);
        if (list.length < 2) continue;
        let i = list.findIndex((p) => p.pane === f.pane);
        i = (i + (c === "next" ? 1 : list.length - 1)) % list.length;
        run("pane.focus", { pane: list[i].pane });
      }
    });
  }
  render(cx) {
    return div().size(0);
  }
}
