import QtQuick
import qs.Common
import "LatexI18n.js" as L10n

QtObject {
    id: root

    property string languageOverride: ""
    readonly property string interfaceLanguage: L10n.resolveLanguage(languageOverride, SessionData.locale, Qt.locale().name)

    function tr(key, values) {
        return L10n.tr(root.interfaceLanguage, key, values);
    }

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
                        title: root.tr("missingDepsTitle"),
                        details: root.tr("missingDepsDetails", [missingTools.join(", ")])
                    });
                },
                0
            );
        });
    }
}
