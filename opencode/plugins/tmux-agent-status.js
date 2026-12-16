// Reports OpenCode state to tmux, herdr style. See README "Agent status in tmux".
// The pane is blocked while a permission is pending, working while any session
// (including subagent sessions) is busy, and done once everything is idle.
import { homedir } from 'node:os'
import { spawn } from 'node:child_process'

const script = `${homedir()}/.local/scripts/tmux-agent-status`

export const TmuxAgentStatus = async () => {
    if (!process.env.TMUX || !process.env.TMUX_PANE) {
        return {}
    }

    const busy = new Set()
    const pending = new Set()
    let last = ''

    const report = (state) => {
        if (state === last) {
            return
        }
        last = state
        const child = spawn(script, ['hook', state, 'opencode'], { stdio: 'ignore', detached: true })
        child.on('error', () => {})
        child.unref()
    }

    const update = () => {
        if (pending.size > 0) {
            report('blocked')
        } else if (busy.size > 0) {
            report('working')
        } else {
            report('done')
        }
    }

    report('idle')

    return {
        event: async ({ event }) => {
            const props = event.properties ?? {}
            switch (event.type) {
                case 'session.status':
                    if (props.status?.type === 'idle') {
                        busy.delete(props.sessionID)
                    } else {
                        busy.add(props.sessionID)
                    }
                    break
                case 'session.idle':
                case 'session.error':
                case 'session.deleted':
                    busy.delete(props.sessionID ?? props.info?.id)
                    break
                case 'permission.asked':
                case 'permission.updated':
                    pending.add(props.id)
                    break
                case 'permission.replied':
                    pending.delete(props.requestID ?? props.permissionID ?? props.id)
                    break
                default:
                    return
            }
            update()
        },
    }
}
