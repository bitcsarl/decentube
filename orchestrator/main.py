"""Orchestrateur : l'architecte découpe la mission, puis chaque tâche est confiée à l'agent adapté."""
import asyncio, json, sys
from pathlib import Path
from claude_agent_sdk import query, ClaudeAgentOptions

ROOT = Path(__file__).resolve().parent.parent
AGENTS = {p.stem: p.read_text() for p in (ROOT / "agents").glob("*.md")}


async def run_agent(role: str, task: str) -> str:
    options = ClaudeAgentOptions(
        system_prompt=AGENTS[role],
        cwd=str(ROOT),
        allowed_tools=["Read", "Write", "Edit", "Bash", "Glob", "Grep"],
        permission_mode="acceptEdits",
    )
    out = []
    async for msg in query(prompt=task, options=options):
        if hasattr(msg, "result") and msg.result:
            out.append(msg.result)
    return "\n".join(out)


async def main(mission: str) -> None:
    plan = await run_agent(
        "architecte",
        f"Mission : {mission}\nRéponds uniquement en JSON : "
        f'[{{"role": <un de {sorted(AGENTS)}>, "tache": "..."}}]',
    )
    tasks = json.loads(plan[plan.index("["): plan.rindex("]") + 1])
    for t in tasks:
        print(f"\n=== {t['role']} : {t['tache']}")
        print(await run_agent(t["role"], t["tache"]))
        if t["role"] != "relecteur":
            print(await run_agent("relecteur", f"Relis le travail fait pour : {t['tache']}"))


if __name__ == "__main__":
    asyncio.run(main(" ".join(sys.argv[1:]) or "Établir la feuille de route du MVP"))
