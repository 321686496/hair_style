
import { appTasks } from '@ohos/hvigor-ohos-plugin';
import { hvigor, HvigorPlugin } from '@ohos/hvigor';
import * as fs from 'fs';
import * as path from 'path';

/**
 * 清理 debug symbol 目录中失效的架构链接。
 *
 * 背景：hvigor 的 CollectDebugSymbol 会为 intermediates/libs/default 下的每个架构目录
 * 在 outputs/default/symbol/release 里建 junction。若此前跑过全架构构建（留下 x86_64），
 * 之后只构建 arm64 时 libs/default/x86_64 会被删掉，但旧的 junction 残留，
 * 导致 PackageApp 打包 app-symbol.zip 时报 ENOENT（仅 WARN，但产物缺失）。
 *
 * 本插件在 PackageApp 执行前扫描 symbol 目录，删除目标已不存在的失效链接。
 */
function cleanupStaleSymbolLinks(): void {
    const symbolRoot = path.resolve(__dirname, 'entry/build/default/outputs/default/symbol');
    const modes = ['release', 'debug'];
    for (const mode of modes) {
        const dir = path.join(symbolRoot, mode);
        let entries: fs.Dirent[];
        try {
            entries = fs.readdirSync(dir, { withFileTypes: true });
        } catch {
            continue;
        }
        for (const entry of entries) {
            if (!entry.isSymbolicLink()) {
                continue;
            }
            const fullPath = path.join(dir, entry.name);
            try {
                fs.statSync(fullPath);
            } catch {
                // 目标已不存在：删除失效 junction，避免打包 app-symbol.zip 时 ENOENT
                try {
                    fs.unlinkSync(fullPath);
                    console.log(`[stale-symbol-cleanup] removed stale link: ${fullPath}`);
                } catch (e) {
                    console.warn(`[stale-symbol-cleanup] failed to remove ${fullPath}: ${e}`);
                }
            }
        }
    }
}

const staleSymbolCleanupPlugin: HvigorPlugin = {
    pluginId: 'stale-symbol-cleanup',
    apply() {
        // 任务图构建完成后注册：此时 PackageApp 已存在于 project 节点上
        hvigor.taskGraphResolved(() => {
            const projectNode = hvigor.getRootNode();
            const packageApp = projectNode.getTaskByName('PackageApp');
            if (!packageApp) {
                return;
            }
            packageApp.beforeRun(() => {
                cleanupStaleSymbolLinks();
            });
        });
    },
};

export default {
    system: appTasks,  /* Built-in plugin of Hvigor. It cannot be modified. */
    plugins: [staleSymbolCleanupPlugin]  /* Custom plugin to extend the functionality of Hvigor. */
}
