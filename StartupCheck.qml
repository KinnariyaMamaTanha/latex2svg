import QtQuick
import qs.Common

QtObject {
    id: root

    function check(done) {
        const requiredTools = ["python3", "latex", "dvisvgm"];
        const missingTools = [];
        const checkNonce = Date.now().toString();
        let remaining = requiredTools.length;

        requiredTools.forEach(tool => {
            Proc.runCommand(
                "latex2svg.startup." + checkNonce + "." + tool,
                ["which", tool],
                (stdout, exitCode) => {
                    if (exitCode !== 0 || stdout.trim().length === 0)
                        missingTools.push(tool);

                    remaining -= 1;
                    if (remaining !== 0)
                        return;

                    if (missingTools.length === 0) {
                        done(null);
                        return;
                    }

                    done({
                        title: "LaTeX to SVG 缺少依赖",
                        details: "请先安装：" + missingTools.join(", ") + "。插件需要 LaTeX 生成 DVI，并由 dvisvgm 转换为 SVG。"
                    });
                },
                0
            );
        });
    }
}
