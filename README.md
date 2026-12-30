# Automatio for Tekton

[Tekton](https://tekton.dev) tasks that hand work to an [Automatio](https://automatio.ai) AI agent.

| Task | What it does |
|---|---|
| [automatio-run](task/automatio-run/1.0) | Gives a task to an agent and keeps the answer as a file and a result |

```sh
kubectl apply -f https://raw.githubusercontent.com/automatio-co/tekton-automatio/main/task/automatio-run/1.0/automatio-run.yaml
```

The task runs without root, with the image of the [automatio command](https://github.com/automatio-co/cli). It needs Tekton Pipelines 0.50 or newer.

Help: [open an issue](https://github.com/automatio-co/tekton-automatio/issues) or write to support@automatio.ai. MIT license.
