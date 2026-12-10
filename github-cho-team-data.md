# Cách dùng Git cho team

> Nội dung nền cho bộ slide 11 trang – Team BI (1 Manager + 3 BI).
> Mục tiêu trước mắt: **cả team dùng trơn tru, không giẫm chân nhau, không conflict giữa các người dùng.**

---

## Slide 1 – Tiêu đề
**Cách dùng Git cho team**
Team BI · Quy trình, quy tắc và cách xử lý lỗi hay gặp

---

## Slide 2 – Quy trình chung: GitHub Flow
Một branch chính `main` (luôn đúng, là bản đang dùng thật) + **mỗi việc một branch riêng**.

```
main  ──●──────────●──────────●──►
         \        /  \        /
          ●──●──●     ●──●──●
        feature/a    fix/b
```

5 bước:
1. **Tách branch** từ `main` mới nhất: `git switch main` → `git pull` → `git switch -c feature/seller-kpi`
2. **Commit nhỏ**, message rõ: `feat: add GMV by category`
3. **Push** lên GitHub: `git push`
4. **Rebase với `main` mới nhất rồi mở Pull Request (PR)** → nhờ đồng nghiệp review
5. **Merge** vào `main` → xóa branch

Đặt tên branch: `feature/…`, `fix/…`, `refactor/…`, `docs/…`
Commit message: `feat:`, `fix:`, `refactor:`, `docs:`, `chore:`

---

## Slide 3 – Vai trò trong team BI: 1 Manager + 3 BI

**Manager – người quản lý repo**
- Thiết lập repo 1 lần: mời thành viên, **khóa `main`** (bắt buộc PR, 1 approval, cấm force push), tạo `.gitignore`, PR template, CODEOWNERS
- **Chia việc qua Issues** sao cho 2 người không sửa cùng file một lúc
- **Bắt buộc duyệt** các phần quan trọng (KPI, dashboard cho lãnh đạo) qua CODEOWNERS
- Là người gỡ rối khi có sự cố lớn (lỡ push sai, lộ mật khẩu)

**3 BI – người làm hằng ngày**
- Mỗi việc một branch riêng, mở PR khi xong
- **Review chéo, xoay vòng** (BI 1 review BI 2, BI 2 review BI 3, BI 3 review BI 1) – không tự duyệt PR của mình
- Được approve → tự **Squash and merge** → xóa branch
- Báo trước trong nhóm khi buộc phải sửa file dùng chung

CODEOWNERS mẫu:
```
*                     @team-bi          # mặc định: ai trong team review cũng được
/kpi/                 @manager          # phần quan trọng: Manager phải duyệt
/dashboards/exec/     @manager
```

---

## Slide 4 – Conflict là gì & vì sao phải hiểu quy tắc
**Conflict** xảy ra khi **2 người sửa cùng một chỗ trong cùng một file**. Git không đoán được bản nào đúng nên dừng lại và hỏi bạn.

Conflict **không phải lỗi** – nó là chuyện bình thường. Mục tiêu là để conflict **ít, nhỏ và dễ gỡ**.

Nếu không nắm quy tắc, chuyện có thể xảy ra:
- **Mất code của đồng nghiệp** – ai đó `push --force` đè lên
- **Số liệu sai lên dashboard** – gộp nhầm code chưa ai kiểm tra
- **Cả team mất hàng giờ gỡ rối** thay vì làm việc
- **Lộ mật khẩu hoặc dữ liệu Tiki** – commit nhầm file `.env`, `.csv`

→ Hiểu quy tắc = làm việc song song mà không giẫm chân nhau.

---

## Slide 5 – 10 quy tắc vàng để không conflict
1. **Không push thẳng lên `main`** – mọi thay đổi đi qua Pull Request
2. **Mỗi người, mỗi việc một branch** – không làm chung branch
3. **Sáng nào cũng cập nhật**: `git switch main` → `git pull` → quay lại branch → `git rebase origin/main` (giải thích ở slide 6)
4. **Commit nhỏ, thường xuyên**; push cuối ngày để có bản sao lưu
5. **Branch sống tối đa 2–3 ngày**, PR nhỏ và gọn
6. **Chia việc theo file/thư mục**; phải sửa file chung thì báo trước trong nhóm
7. **Không `push --force`, không rebase `main`** (chỉ dùng `--force-with-lease` trên branch của riêng mình)
8. **Muốn hoàn tác trên `main` thì dùng `git revert`**, không xóa lịch sử
9. **Không commit dữ liệu, mật khẩu** – tạo `.gitignore` ngay từ đầu
10. **File `.pbix` / `.xlsx`: mỗi lúc chỉ 1 người sửa** (Git không gộp được loại file này)

**Thói quen mỗi ngày:**
Sáng: pull `main` + rebase → Làm: commit nhỏ → Chiều: push → Xong việc: mở PR → Được duyệt: merge + xóa branch

---

## Slide 6 – Rebase là gì & vì sao bắt buộc?

**Tình huống:** Thứ Hai bạn tách branch từ `main` để làm báo cáo seller. Đến thứ Tư, đồng nghiệp đã merge thêm 2 thay đổi (C, D) vào `main`. Branch của bạn vẫn dựa trên **bản `main` cũ**.

```
Trước khi rebase                      Sau khi rebase
main:  A ── B ── C ── D               main:  A ── B ── C ── D
             \                                               \
bạn:          X ── Y                  bạn:                    X' ── Y'
(thiếu C, D)                          (đã có C, D, việc của bạn nằm phía sau)
```

**Rebase là gì?**
Nhấc các commit của bạn lên và đặt lại **lên trên `main` mới nhất**, như thể bạn vừa bắt đầu làm từ bản mới nhất.
Ví von: bạn viết thêm 2 trang vào bản nháp tài liệu chung, trong lúc đó người khác đã sửa bản gốc. Rebase = lấy bản gốc mới nhất rồi chép lại 2 trang của bạn vào cuối.

**Nếu không rebase (không cập nhật branch với `main`) thì sao?**
- **Code đúng trên máy bạn nhưng sai khi gộp vào `main`.** Ví dụ: đồng nghiệp đã đổi tên cột `order_date` → `created_date`, query của bạn vẫn dùng tên cũ → sau khi merge, dashboard báo lỗi hoặc ra số sai.
- **Conflict dồn cục ở cuối**: làm càng lâu không cập nhật, càng nhiều chỗ đụng nhau, gỡ một lần rất mệt.
- **Người review phải gánh conflict thay bạn**, trong khi chính bạn mới là người hiểu code của mình nhất.
- Nếu cập nhật bằng `git merge` thay vì rebase: lịch sử đầy commit "Merge branch 'main' into…", Graph rối, khó tra ai sửa gì.

**Vì sao team bắt buộc rebase trước khi mở PR?**
1. **Conflict được phát hiện sớm và nhỏ**, ngay trên máy bạn, do chính bạn gỡ.
2. **PR được kiểm tra trên đúng `main` hiện tại** → cái gì đã review là cái sẽ chạy thật.
3. **PR chỉ chứa đúng thay đổi của bạn** → review nhanh, dễ hiểu.
4. **Lịch sử thẳng, gọn** → dễ revert, dễ tra cứu.

**Cách làm (mỗi sáng và trước khi mở PR):**
```bash
git fetch origin
git rebase origin/main
# Có conflict: sửa file → git add <file> → git rebase --continue
# Muốn bỏ dở, quay về như cũ: git rebase --abort
git push --force-with-lease      # cần vì rebase đã tạo lại commit
```

⚠️ **Chỉ rebase branch của riêng bạn.** Không bao giờ rebase `main` hay branch người khác đang dùng: rebase tạo lại commit với mã mới, máy của đồng nghiệp sẽ bị lệch lịch sử, commit bị nhân đôi, thậm chí mất code.

---

## Slide 7 – Lỗi hay gặp (1): khi đồng bộ với team

| Lỗi bạn thấy | Nguyên nhân | Cách sửa | Cách tránh |
|---|---|---|---|
| `! [rejected] … (fetch first)` khi push | Người khác đã push lên **cùng branch** trước bạn | `git pull --rebase` → `git push` | Mỗi người một branch riêng |
| `CONFLICT (content): Merge conflict in x.sql` | 2 người sửa cùng dòng trong cùng file | Mở file trong VS Code → chọn *Accept Current / Incoming / Both* → `git add x.sql` → `git rebase --continue`. Không chắc → **hỏi người kia**. Bỏ dở: `git rebase --abort` | Chia việc theo file, branch ngắn, rebase mỗi sáng |
| `Your branch is behind 'origin/main' by 5 commits` | Bạn đang làm trên code cũ | `git pull` (đang ở `main`) hoặc `git rebase origin/main` (đang ở branch) | Sáng nào cũng pull `main` |
| `Your local changes would be overwritten by checkout/merge` | Còn thay đổi chưa commit mà đã chuyển branch hoặc pull | `git stash` → pull/chuyển branch → `git stash pop` | Commit trước khi chuyển việc |

---

## Slide 8 – Lỗi hay gặp (2): thao tác nhầm & an toàn

| Lỗi | Cách sửa | Cách tránh |
|---|---|---|
| **Lỡ commit trên `main`** (chưa push) | `git switch -c feature/x` (giữ commit sang branch mới) → `git switch main` → `git reset --hard origin/main` | Nhìn tên branch ở góc dưới VS Code trước khi commit; khóa `main` trên GitHub |
| **Commit nhầm branch** | Sang branch đúng → `git cherry-pick <hash>`; xóa ở branch sai | Như trên |
| **Code lỗi đã vào `main`** | `git revert <hash>` → mở PR | Review kỹ, chạy thử trên dev trước khi merge |
| **Kẹt trong màn hình Vim** khi commit | `Esc` → gõ `:wq` → Enter | `git commit -m "..."` hoặc `git config --global core.editor "code --wait"` |
| **Lỡ commit mật khẩu / dữ liệu** | **Đổi mật khẩu ngay**, báo Manager; `git rm --cached <file>` + thêm vào `.gitignore` | `.gitignore` từ đầu, mật khẩu để trong `.env` |
| **Code của đồng nghiệp biến mất** sau khi ai đó force push | Người có bản cũ dùng `git reflog` tìm lại commit rồi push lại; báo Manager | Cấm force push trên `main` |
| **Conflict file `.pbix` / `.xlsx`** | Không gộp được: chọn giữ 1 bản (`git checkout --theirs <file>` hoặc `--ours`), người kia làm lại phần của mình | Mỗi file 1 người sửa tại một thời điểm; Power BI dùng `.pbip` |

---

## Slide 9 – Pull Request & Code Review
**PR = "Đây là thay đổi của tôi, nhờ mọi người xem giúp trước khi đưa vào main".**

Người mở PR:
- Mô tả: thay đổi gì, ảnh hưởng bảng/báo cáo nào, đã kiểm tra thế nào
- PR nhỏ (dưới ~400 dòng); chưa xong thì mở **Draft PR** để xin góp ý sớm
- Rebase với `main` mới nhất trước khi mở PR → không mang conflict sang người review

Người review (tab **Files changed**):
- Comment theo dòng, dùng **Suggestion** để đề xuất sửa
- **Approve** hoặc **Request changes**

Checklist review cho team BI:
- JOIN có làm nhân dòng không?
- NULL, biên ngày (`<` hay `<=`), timezone
- Số liệu có khớp nguồn đã xác nhận?
- Có quét toàn bảng lớn không?
- Đổi/xóa cột có làm vỡ dashboard không?

---

## Slide 10 – Bảng lệnh "cứu hộ" (in ra dán cạnh màn hình)

| Muốn… | Lệnh |
|---|---|
| Xem mình đang ở branch nào, có gì thay đổi | `git status` |
| Cập nhật `main` | `git switch main` → `git pull` |
| Cập nhật branch của mình với `main` | `git fetch` → `git rebase origin/main` |
| Cất tạm việc đang làm dở | `git stash` … `git stash pop` |
| Sửa message commit cuối (chưa push) | `git commit --amend -m "..."` |
| Bỏ thay đổi chưa commit của 1 file | `git restore <file>` |
| Hoàn tác commit đã lên `main` | `git revert <hash>` |
| Chuyển commit sang branch khác | `git cherry-pick <hash>` |
| Tưởng mất commit | `git reflog` |
| Ai sửa dòng này, khi nào | `git blame <file>` |

---

## Slide 11 – Tính năng GitHub giúp làm việc hiệu quả hơn
| Tính năng | Dùng để làm gì |
|---|---|
| **Issues** | Mỗi yêu cầu/bug là 1 phiếu việc, có người phụ trách, label (`bug`, `report`, `urgent`) |
| **Projects** | Bảng Kanban: To do → In progress → In review → Done |
| **`Closes #12`** | Ghi trong PR → merge xong tự đóng Issue #12 |
| **PR template** | Mẫu điền sẵn để không quên thông tin |
| **Releases / Tags** | Đánh dấu phiên bản báo cáo để quay lại khi cần |
| **`docs/` hoặc Wiki** | Data dictionary, định nghĩa KPI dùng chung |

Mẹo nhanh:
- Nhấn **`.`** trên trang repo → sửa code ngay trên trình duyệt
- Nhấn **`t`** → tìm file nhanh
- VS Code: extension **GitHub Pull Requests** (review PR) và **GitLens** (xem ai sửa từng dòng)
