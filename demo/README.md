# Demo Git cho Team BI

Script `git-demo.sh` dựng sẵn từng tình huống lỗi để demo trực tiếp. Nó tạo một "GitHub giả" ngay trên máy (`~/git-demo/origin.git`) và 2 người dùng giả **An** (`~/git-demo/an`) và **Bình** (`~/git-demo/binh`). Script **không đụng tới repo thật**.

## Cách dùng

```bash
bash demo/git-demo.sh                 # xem danh sách tình huống
bash demo/git-demo.sh rebase          # dựng tình huống, in ra các lệnh cần gõ
code ~/git-demo/an                    # mở bằng VS Code để thấy conflict, Source Control
```

- Mỗi lần chạy, script xóa sạch `~/git-demo` rồi dựng lại từ đầu. Demo hỏng thì cứ chạy lại.
- Trong demo đã có sẵn lệnh `git lg` để xem đồ thị commit của mọi branch. Nên gõ `git lg` trước và sau mỗi bước.
- Khi demo xong: `bash demo/git-demo.sh clean`.

## Thứ tự gợi ý khi trình bày

| Slide | Lệnh | Khán giả sẽ thấy |
|---|---|---|
| 6 | `rebase` | Branch dựa trên `main` cũ → `git rebase origin/main` → `push` bị từ chối → `push --force-with-lease` |
| 6–7 | `rebase-conflict` | `CONFLICT` khi rebase, gỡ trong VS Code, `--continue` / `--abort` |
| 7 | `rejected` | `! [rejected] (fetch first)` khi 2 người làm chung branch |
| 7 | `behind` | `git status` báo "up to date" dù thực tế đang chậm, phải `fetch` xong mới thấy "behind by 5" |
| 7 | `overwritten` | `would be overwritten by checkout` → `git stash` |
| 8 | `commit-on-main` | Lỡ commit trên `main` → chuyển commit sang branch mới, `reset` lại `main` |
| 8 | `wrong-branch` | Commit nhầm branch → `cherry-pick` |
| 8 | `revert` | Code lỗi đã vào `main` → `git revert` (không xóa lịch sử) |
| 8 | `secret` | Lỡ commit `.env` và file `.csv` → `rm --cached` + `.gitignore` + `--amend` |
| 8 | `force-push` | `--force-with-lease` chặn được, `--force` thì xóa mất code của Bình → Bình cứu lại bằng `reflog` |
| 8 | `binary` | Không gộp được file `.xlsx`; khi rebase thì `ours`/`theirs` bị **đảo ngược** |
| 8 | `vim` | Bị kẹt trong Vim → `Esc` `:wq` |

Nếu thiếu thời gian, chọn 4 tình huống: `rebase`, `rebase-conflict`, `rejected`, `force-push`.

## Mẹo khi demo

- **Chia đôi màn hình terminal**: bên trái `cd ~/git-demo/an`, bên phải `cd ~/git-demo/binh`. Người xem sẽ thấy rõ có 2 người đang làm song song.
- Nên **gõ từng lệnh tay**, đừng copy cả khối, và dừng lại để mọi người đọc thông báo lỗi. Mục tiêu là để team nhận ra lỗi khi gặp ngoài đời.
- Ở `force-push`, nên hỏi khán giả trước khi gõ `--force`: "Commit của Bình đang ở đâu?"
- Để demo không bị chặn ở bước mở editor, có thể cài trước `git config --global core.editor "code --wait"`. Riêng tình huống `vim` đã tự ép dùng Vim.
