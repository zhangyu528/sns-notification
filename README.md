# Feishu SNS Notification Action

A GitHub Action to send rich interactive card notifications to Feishu.

## Usage

Add the following step to your workflow:

```yaml
- name: Notify Feishu
  uses: zhangyu528/sns-notification@main # Replace with the actual repository path
  with:
    feishu_webhook: ${{ secrets.FEISHU_WEBHOOK }}
```

## Inputs

| Name | Description | Required | Default |
|------|-------------|----------|---------|
| `feishu_webhook` | The Feishu Webhook URL | Yes | - |
| `commit_message` | Optional commit message override | No | `${{ github.event.head_commit.message }}` |
| `color` | Header color (green, red, etc.) | No | `green` |

## Requirements

The runner must have the following installed:
- `bash`
- `jq`
- `curl`

(Note: All standard GitHub hosted runners have these pre-installed.)
