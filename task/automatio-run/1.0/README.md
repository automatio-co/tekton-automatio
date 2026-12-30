# Automatio agent task

Gives a task to an [Automatio](https://automatio.ai) AI agent from a Tekton pipeline and keeps the answer. The agent can search the web and read pages, and answers with text.

## Install

```sh
kubectl apply -f https://raw.githubusercontent.com/automatio-co/tekton-automatio/main/task/automatio-run/1.0/automatio-run.yaml
```

You need an API key with **Agent runs** switched on: make one at [automatio.ai/integrations](https://automatio.ai/integrations?tab=api-keys). An account is free to start. Put it into a Secret:

```sh
kubectl create secret generic automatio --from-literal=api-key="$AUTOMATIO_API_KEY"
```

## Use

```yaml
apiVersion: tekton.dev/v1
kind: TaskRun
metadata:
  generateName: release-notes-
spec:
  taskRef:
    name: automatio-run
  params:
    - name: goal
      value: What breaks between Node.js 24 and 26? List it with links.
  workspaces:
    - name: output
      persistentVolumeClaim:
        claimName: reports
```

## Parameters

| Name | Default | Meaning |
|---|---|---|
| `goal` | | what the agent should do, in plain words |
| `input-file` | | a file in the workspace that belongs to the goal, for example a test log |
| `output-file` | `automatio-result.md` | the file in the workspace that gets the answer |
| `wait-minutes` | `15` | how long to wait; the work goes on in your account after that |
| `model` | | AI model for this task, otherwise the default of your account |
| `api-key-secret` | `automatio` | the Secret with the key under the name `api-key` |

## Workspace and results

- Workspace `output` (optional): gets the whole answer. The user 1000 must be able to write into it, for example with `podTemplate.securityContext.fsGroup: 1000`.
- Result `answer`: the first 1,500 characters. Result `task-id`: the id of the task in Automatio.

## Good to know

- The goal and the input file are sent to `automatio.ai`. Leave secrets out of them. Together they hold at most 25,000 characters. [Privacy policy](https://automatio.ai/privacy)
- Every run uses credits of your account.
- The answers are written by an AI and can be wrong or incomplete.
- Exit codes: 1 the agent's task failed or the key was refused, 2 a wrong setting, 3 the agent asks something and waits (answer at automatio.ai), 4 the time was over and the task still runs.

Help: [open an issue](https://github.com/automatio-co/tekton-automatio/issues) or write to support@automatio.ai. MIT license.
