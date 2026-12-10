#!/usr/bin/env bash
# =====================================================================
# git-demo.sh – Dựng sẵn tình huống để demo các lỗi Git và rebase.
#
# Script tạo một "GitHub giả" ngay trên máy (thư mục origin.git) và
# 2 người dùng giả là An và Bình (2 bản clone). Không đụng repo thật.
#
# Cách dùng:
#   bash demo/git-demo.sh              # xem danh sách tình huống
#   bash demo/git-demo.sh rebase       # dựng tình huống "rebase"
#
# Mỗi lần chạy sẽ XÓA và dựng lại thư mục demo (mặc định ~/git-demo).
# Đổi chỗ: DEMO_DIR=/duong/dan bash demo/git-demo.sh rebase
# =====================================================================
set -euo pipefail

DEMO_DIR="${DEMO_DIR:-$HOME/git-demo}"

# ---------- tiện ích --------------------------------------------------

bold()  { printf '\033[1m%s\033[0m\n' "$*"; }
title() { echo; printf '\033[1;36m=== %s ===\033[0m\n' "$*"; echo; }

# Cấu hình 1 bản clone cho 1 người
configure() { # <thư mục> <tên>
  git -C "$1" config user.name "$2"
  git -C "$1" config user.email "$2@demo.local"
  git -C "$1" config alias.lg "log --oneline --graph --all --decorate"
  git -C "$1" config advice.detachedHead false
}

# Ghi nội dung vào file, add, commit
commit_file() { # <người> <file> <nội dung> <message>
  local dir="$DEMO_DIR/$1"
  mkdir -p "$(dirname "$dir/$2")"
  printf '%s\n' "$3" > "$dir/$2"
  git -C "$dir" add "$2"
  git -C "$dir" commit -q -m "$4"
}

# File nhị phân giả lập .xlsx (có byte NUL nên Git coi là binary)
write_binary() { # <đường dẫn> <nhãn>
  mkdir -p "$(dirname "$1")"
  printf 'PK\003\004\000\000fake-excel\000%s\000' "$2" > "$1"
}

run() { # <người> <lệnh git...>
  local who="$1"; shift
  git -C "$DEMO_DIR/$who" "$@" -q
}

short_hash() { git -C "$DEMO_DIR/$1" rev-parse --short "$2"; }

ORDERS_V1="SELECT
    order_id,
    seller_id,
    order_date,
    gmv
FROM fact_orders
WHERE order_date >= '2026-12-01';"

DEC1="'2026-12-01'"
NOV1="'2026-11-01'"
DELIVERED="$DEC1
  AND status = 'delivered'"

KPI_V1="SELECT
    seller_id,
    SUM(gmv) AS total_gmv
FROM fact_orders
GROUP BY seller_id;"

# Xóa và dựng lại: origin.git + main ban đầu + clone cho An và Bình
setup() {
  rm -rf "$DEMO_DIR"
  mkdir -p "$DEMO_DIR"
  git init -q --bare -b main "$DEMO_DIR/origin.git"

  git clone -q "$DEMO_DIR/origin.git" "$DEMO_DIR/_seed" 2>/dev/null
  configure "$DEMO_DIR/_seed" "Manager"
  commit_file _seed README.md "# Repo demo Team BI" "chore: init repo"
  commit_file _seed sql/orders.sql "$ORDERS_V1" "feat: add orders query"
  commit_file _seed sql/seller_kpi.sql "$KPI_V1" "feat: add seller KPI"
  write_binary "$DEMO_DIR/_seed/reports/seller_report.xlsx" "v1"
  git -C "$DEMO_DIR/_seed" add reports/seller_report.xlsx
  git -C "$DEMO_DIR/_seed" commit -q -m "feat: add seller report"
  git -C "$DEMO_DIR/_seed" push -q -u origin main
  rm -rf "$DEMO_DIR/_seed"

  git clone -q "$DEMO_DIR/origin.git" "$DEMO_DIR/an"
  git clone -q "$DEMO_DIR/origin.git" "$DEMO_DIR/binh"
  configure "$DEMO_DIR/an" "An"
  configure "$DEMO_DIR/binh" "Binh"
}

footer() {
  echo
  bold "Mẹo: 'git lg' = xem đồ thị commit của mọi branch (đã cài sẵn trong demo)."
  bold "Mở VS Code: code $DEMO_DIR/an   |   Dựng lại từ đầu: chạy lại lệnh vừa rồi."
}

# ---------- các tình huống ---------------------------------------------

demo_rebase() {
  setup
  # An tách branch từ main, làm 2 commit X, Y, push
  run an switch -c feature/seller-kpi
  commit_file an sql/gmv_by_category.sql "SELECT category, SUM(gmv) AS gmv
FROM fact_orders
GROUP BY category;" "feat: add GMV by category"
  commit_file an sql/gmv_by_category.sql "SELECT category, SUM(gmv) AS gmv, COUNT(*) AS orders
FROM fact_orders
GROUP BY category;" "feat: add order count"
  run an push -u origin feature/seller-kpi

  # Trong lúc đó Bình merge 2 thay đổi C, D vào main
  commit_file binh sql/orders.sql "${ORDERS_V1//order_date/created_date}" \
    "refactor: rename order_date to created_date"
  commit_file binh docs/kpi.md "GMV = tổng giá trị đơn hàng (chưa trừ hủy)" \
    "docs: add KPI definitions"
  run binh push origin main

  title "Slide 6 – Rebase: branch của An đang dựa trên main cũ"
  cat <<EOF
Tình huống: An tách branch feature/seller-kpi, làm 2 commit.
Trong lúc đó Bình đã đưa 2 commit mới (C, D) vào main.

cd $DEMO_DIR/an
git lg                          # chưa fetch: An chưa biết main đã thay đổi
git fetch origin
git lg                          # origin/main đã đi trước, branch An bị tách ra
git status
git rebase origin/main          # nhấc 2 commit của An đặt lên main mới nhất
git lg                          # lịch sử thẳng: C, D rồi đến X', Y'
git push                        # BỊ TỪ CHỐI vì rebase tạo commit mới
git push --force-with-lease     # đúng cách: chỉ ghi đè branch của mình
EOF
  footer
}

demo_rebase_conflict() {
  setup
  run an switch -c feature/orders-filter
  commit_file an sql/orders.sql "${ORDERS_V1/$DEC1/$DELIVERED}" "feat: only count delivered orders"
  run an push -u origin feature/orders-filter

  commit_file binh sql/orders.sql "${ORDERS_V1/$DEC1/$NOV1}" \
    "fix: report starts from November"
  run binh push origin main

  title "Slide 7 – CONFLICT khi rebase (2 người sửa cùng 1 dòng)"
  cat <<EOF
Tình huống: An thêm điều kiện status, Bình đổi ngày bắt đầu,
cả 2 cùng sửa dòng WHERE trong sql/orders.sql.

cd $DEMO_DIR/an
git fetch origin
git rebase origin/main          # CONFLICT (content): Merge conflict in sql/orders.sql
git status                      # xem file nào bị conflict
code .                          # mở file -> Accept Current / Incoming / Both
                                # (giữ cả ngày mới của Bình lẫn điều kiện của An)
git add sql/orders.sql
git rebase --continue           # nếu mở editor: lưu và đóng (vim: Esc, :wq)
git push --force-with-lease

Muốn bỏ dở, quay về như trước khi rebase:  git rebase --abort
EOF
  footer
}

demo_rejected() {
  setup
  run an switch -c feature/shared
  run an push -u origin feature/shared
  run binh fetch
  run binh switch feature/shared
  commit_file binh sql/refund.sql "SELECT * FROM fact_refunds;" "feat: add refund query"
  run binh push
  commit_file an sql/cancel.sql "SELECT * FROM fact_cancels;" "feat: add cancel query"

  title "Slide 7 – push bị từ chối: ! [rejected] (fetch first)"
  cat <<EOF
Tình huống: An và Bình làm CHUNG branch feature/shared (sai quy tắc 2).
Bình đã push trước, An push sau.

cd $DEMO_DIR/an
git push                        # ! [rejected] ... (fetch first)
git pull --rebase               # lấy commit của Bình, đặt commit của An lên trên
git lg
git push                        # thành công

Cách tránh: mỗi người một branch riêng.
EOF
  footer
}

demo_behind() {
  setup
  for i in 1 2 3 4 5; do
    commit_file binh "docs/note_$i.md" "Ghi chú $i" "docs: add note $i"
  done
  run binh push origin main

  title "Slide 7 – Your branch is behind 'origin/main' by 5 commits"
  cat <<EOF
Tình huống: Bình đã đưa 5 commit vào main, An chưa cập nhật.

cd $DEMO_DIR/an
git status                      # "up to date" – SAI! Git chưa hỏi lại GitHub
git fetch
git status                      # behind 'origin/main' by 5 commits
git pull                        # cập nhật main
git lg

Bài học: 'up to date' chỉ đúng với lần fetch gần nhất. Sáng nào cũng pull.
EOF
  footer
}

demo_overwritten() {
  setup
  run an switch -c feature/b
  commit_file an sql/orders.sql "${ORDERS_V1/gmv/gmv_after_discount}" "fix: use GMV after discount"
  run an switch main
  run an switch -c feature/a
  printf '%s\n' "${ORDERS_V1/gmv/gmv_before_tax}" > "$DEMO_DIR/an/sql/orders.sql"

  title "Slide 7 – Your local changes would be overwritten by checkout"
  cat <<EOF
Tình huống: An đang sửa dở sql/orders.sql trên feature/a (chưa commit)
và muốn chuyển sang feature/b – branch này cũng sửa file đó.

cd $DEMO_DIR/an
git status                      # có thay đổi chưa commit
git switch feature/b            # error: ... would be overwritten by checkout
git stash                       # cất tạm việc đang làm dở
git switch feature/b            # chuyển được
git switch feature/a            # quay lại
git stash pop                   # lấy lại việc đang làm dở
git status

Cách tránh: commit trước khi chuyển việc.
EOF
  footer
}

demo_commit_on_main() {
  setup
  commit_file an sql/seller_kpi.sql "${KPI_V1/SUM(gmv) AS total_gmv/SUM(gmv) AS total_gmv,
    COUNT(*) AS orders}" "feat: add order count to seller KPI"

  title "Slide 8 – Lỡ commit trên main (chưa push)"
  cat <<EOF
Tình huống: An quên tạo branch, commit thẳng trên main.

cd $DEMO_DIR/an
git status                      # On branch main, ahead of 'origin/main' by 1 commit
git switch -c feature/seller-orders   # đưa commit sang branch mới
git switch main
git reset --hard origin/main    # trả main về giống GitHub
git lg                          # commit nằm ở feature/seller-orders, main sạch

Cách tránh: nhìn tên branch ở góc dưới VS Code trước khi commit; khóa main.
EOF
  footer
}

demo_wrong_branch() {
  setup
  run an switch -c feature/orders-fix
  run an switch main
  run an switch -c feature/seller-kpi
  commit_file an sql/orders.sql "${ORDERS_V1/$DEC1/$NOV1}" \
    "fix: orders start from November"
  local h; h=$(short_hash an HEAD)

  title "Slide 8 – Commit nhầm branch"
  cat <<EOF
Tình huống: commit "fix: orders..." lẽ ra phải ở feature/orders-fix
nhưng An lại commit trên feature/seller-kpi. Hash của commit: $h

cd $DEMO_DIR/an
git log --oneline -1            # $h fix: orders start from November
git switch feature/orders-fix
git cherry-pick $h              # chép commit sang branch đúng
git switch feature/seller-kpi
git reset --hard HEAD~1         # xóa ở branch sai (chỉ khi CHƯA push)
git lg
EOF
  footer
}

demo_revert() {
  setup
  commit_file binh sql/seller_kpi.sql "${KPI_V1/SUM(gmv)/SUM(gmv) * 2}" \
    "feat: update GMV formula"
  local bad; bad=$(short_hash binh HEAD)
  commit_file binh docs/kpi.md "GMV = tổng giá trị đơn hàng" "docs: add KPI definitions"
  run binh push origin main
  run an pull

  title "Slide 8 – Code lỗi đã vào main → git revert"
  cat <<EOF
Tình huống: commit $bad nhân đôi GMV đã được merge vào main,
sau đó còn có commit khác. Dashboard đang ra số sai.

cd $DEMO_DIR/an
git lg
git show $bad                   # xem commit lỗi
git switch -c fix/revert-gmv-formula
git revert $bad                 # tạo commit MỚI đảo ngược $bad (lưu và đóng editor)
git lg                          # lịch sử giữ nguyên, thêm 1 commit "Revert ..."
cat sql/seller_kpi.sql          # công thức đã về như cũ
git push -u origin fix/revert-gmv-formula   # rồi mở PR như bình thường

KHÔNG dùng reset + push --force trên main: xóa lịch sử của cả team.
EOF
  footer
}

demo_secret() {
  setup
  run an switch -c feature/db-connect
  printf 'DB_HOST=bi-db.internal\nDB_PASSWORD=MatKhau@123\n' > "$DEMO_DIR/an/.env"
  mkdir -p "$DEMO_DIR/an/data"
  printf 'order_id,customer_phone,gmv\n1001,0901234567,250000\n' > "$DEMO_DIR/an/data/orders_export.csv"
  printf 'import os\nDB_PASSWORD = os.environ["DB_PASSWORD"]\n' > "$DEMO_DIR/an/connect.py"
  git -C "$DEMO_DIR/an" add -A
  git -C "$DEMO_DIR/an" commit -q -m "feat: connect to BI database"

  title "Slide 8 – Lỡ commit mật khẩu / dữ liệu"
  cat <<EOF
Tình huống: repo chưa có .gitignore, An 'git add -A' và commit luôn
.env (mật khẩu) và data/orders_export.csv (dữ liệu khách hàng).

cd $DEMO_DIR/an
git show --stat HEAD            # thấy .env và data/ nằm trong commit

# Sửa (CHƯA push): gỡ khỏi Git, giữ file trên máy, sửa lại chính commit đó
git rm --cached .env
git rm -r --cached data
printf '.env\ndata/\n*.csv\n' > .gitignore
git add .gitignore
git commit --amend --no-edit
git show --stat HEAD            # chỉ còn connect.py và .gitignore
git status                      # .env, data/ không còn hiện ra nữa

Nếu ĐÃ push: làm như trên (commit mới thay vì --amend), nhưng mật khẩu vẫn
còn trong lịch sử → ĐỔI MẬT KHẨU NGAY và báo Manager.
EOF
  footer
}

demo_force_push() {
  setup
  run an switch -c feature/shared
  run an push -u origin feature/shared
  run binh fetch
  run binh switch feature/shared
  commit_file binh sql/refund.sql "SELECT * FROM fact_refunds;" "feat: add refund query (Binh)"
  run binh push
  commit_file an sql/cancel.sql "SELECT * FROM fact_cancels;" "feat: add cancel query (An)"

  title "Slide 8 – push --force làm mất code đồng nghiệp"
  cat <<EOF
Tình huống: An và Bình chung branch feature/shared. Bình đã push,
An bị từ chối và "chữa cháy" bằng --force.

--- Phần 1: An gây sự cố ---
cd $DEMO_DIR/an
git push                        # rejected (fetch first)
git push --force-with-lease     # cũng bị từ chối (stale info) – nó đang bảo vệ bạn!
git push --force                # THÀNH CÔNG – commit của Bình bị xóa khỏi GitHub
git ls-remote origin            # so sánh: branch trên GitHub giờ là commit của An

--- Phần 2: Bình cứu code ---
cd $DEMO_DIR/binh
git fetch
git status                      # have diverged
git reflog                      # vẫn thấy "feat: add refund query (Binh)"
git rebase origin/feature/shared  # đặt commit của Bình lên trên commit của An
git lg
git push

Bài học: không bao giờ --force. --force-with-lease chỉ dùng trên branch của riêng
mình (và đừng 'git fetch' ngay trước nó – fetch làm lease mất tác dụng).
EOF
  footer
}

demo_binary() {
  setup
  run an switch -c feature/report-an
  write_binary "$DEMO_DIR/an/reports/seller_report.xlsx" "v2-An"
  git -C "$DEMO_DIR/an" commit -q -am "feat: add chart to seller report"
  run an push -u origin feature/report-an

  write_binary "$DEMO_DIR/binh/reports/seller_report.xlsx" "v2-Binh"
  git -C "$DEMO_DIR/binh" commit -q -am "feat: add filter to seller report"
  run binh push origin main

  title "Slide 8 – Conflict file .xlsx / .pbix (Git không gộp được)"
  cat <<EOF
Tình huống: An và Bình cùng sửa reports/seller_report.xlsx.

cd $DEMO_DIR/an
git fetch origin
git rebase origin/main          # warning: Cannot merge binary files
                                # -> chỉ được chọn 1 trong 2 bản

!! Khi REBASE, ours/theirs bị ĐẢO so với cảm giác:
   --ours   = bản trên main (của Bình)
   --theirs = bản của chính An (commit đang được đặt lại)

# Giữ bản của An:
git checkout --theirs reports/seller_report.xlsx
git add reports/seller_report.xlsx
git rebase --continue

# Hoặc giữ bản của Bình (An làm lại phần của mình sau):
#   git checkout --ours reports/seller_report.xlsx
#   git add reports/seller_report.xlsx
#   git rebase --continue      # nếu báo "nothing to commit": git rebase --skip

Cách tránh: mỗi file .xlsx/.pbix chỉ 1 người sửa tại một thời điểm; dùng .pbip.
EOF
  footer
}

demo_vim() {
  setup
  git -C "$DEMO_DIR/an" config core.editor vim
  printf -- '-- tổng hợp đơn theo seller\n' >> "$DEMO_DIR/an/sql/seller_kpi.sql"
  git -C "$DEMO_DIR/an" add sql/seller_kpi.sql

  title "Slide 8 – Kẹt trong màn hình Vim khi commit"
  cat <<EOF
Tình huống: An gõ 'git commit' mà quên -m, Git mở Vim.

cd $DEMO_DIR/an
git commit                      # vào Vim
   i            -> chế độ gõ chữ, gõ: docs: add comment
   Esc          -> thoát chế độ gõ
   :wq  Enter   -> lưu và thoát (commit xong)
   (muốn hủy:  Esc  :q!  Enter)

Cách tránh:
git commit -m "docs: add comment"
git config --global core.editor "code --wait"   # dùng VS Code làm editor
EOF
  footer
}

usage() {
  cat <<EOF
Dựng tình huống demo Git cho Team BI (thư mục: $DEMO_DIR)

  bash demo/git-demo.sh <tình huống>

  Slide 6 – Rebase
    rebase            Branch dựa trên main cũ -> rebase -> push --force-with-lease
    rebase-conflict   Rebase gặp CONFLICT, gỡ conflict, --continue / --abort

  Slide 7 – Lỗi khi đồng bộ
    rejected          ! [rejected] (fetch first) khi 2 người chung branch
    behind            Your branch is behind 'origin/main' by 5 commits
    overwritten       Local changes would be overwritten -> git stash

  Slide 8 – Thao tác nhầm & an toàn
    commit-on-main    Lỡ commit trên main
    wrong-branch      Commit nhầm branch -> cherry-pick
    revert            Code lỗi đã vào main -> git revert
    secret            Lỡ commit mật khẩu / dữ liệu
    force-push        push --force làm mất code + cứu bằng reflog
    binary            Conflict file .xlsx (ours/theirs khi rebase)
    vim               Kẹt trong Vim

    clean             Xóa thư mục demo
EOF
}

case "${1:-}" in
  rebase)          demo_rebase ;;
  rebase-conflict|conflict) demo_rebase_conflict ;;
  rejected)        demo_rejected ;;
  behind)          demo_behind ;;
  overwritten)     demo_overwritten ;;
  commit-on-main)  demo_commit_on_main ;;
  wrong-branch)    demo_wrong_branch ;;
  revert)          demo_revert ;;
  secret)          demo_secret ;;
  force-push)      demo_force_push ;;
  binary)          demo_binary ;;
  vim)             demo_vim ;;
  clean)           rm -rf "$DEMO_DIR"; echo "Đã xóa $DEMO_DIR" ;;
  *)               usage ;;
esac
