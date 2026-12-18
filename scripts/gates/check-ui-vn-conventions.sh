#!/usr/bin/env bash
# ui-vn-conventions (lock) — giao diện theo Quy ước giao diện người dùng VN (handbook standards/UI_VN.md).
# LUAT §5 L11 · căn cứ BH-048 (EH 24–28/10/2026: mã máy, số không dấu chấm, ngày kiểu Mỹ lọt tới PO khi UAT — sửa 3 lần).
#
# Quét tệp giao diện (.tsx .jsx .vue .svelte .astro .html), bỏ test/e2e/fixture/build. Bắt những gì ĐỌC ĐƯỢC từ mã nguồn:
#   Luật 1  ô số gốc của trình duyệt: type="number", inputMode/inputmode numeric|decimal  ⇒ dùng ô số chung (dấu chấm hàng nghìn)
#   Luật 2  mã máy trong chữ hiện ra: chữ SNAKE_CASE viết hoa giữa thẻ (>PENDING_USE<), {x.id} {x.uuid} {x.key} {err.code}
#           {err.name} {err.stack} hiện giữa thẻ
#   Luật 3  giới hạn của máy: MAX_SAFE_INTEGER, MAX_VALUE, 9007199254740991 (mọi cách ngăn), 2147483647
#   Luật 2  (máy chủ, 27/11/2026) câu người dùng đọc — chuỗi có tiếng Việt trong .sql .rs .ts .py .go… — lẫn mã nội bộ: a.b_c, ham(),
#           ten_bien, (ten-lenh). Bỏ chú thích, dòng nhật ký (tracing/log/console/RAISE NOTICE…), thư mục test/docs. lib/loi-may-chu.awk
#   Luật 4  ô ngày gốc: type="date|datetime-local|month|week|time"; toLocaleDateString()/toLocaleString() không tham số hoặc 'en-…';
#           chuỗi định dạng kiểu Mỹ MM/DD/YYYY
#   Luật 17+21 (18/12/2026) CÂU CẤM bảng 21.9 trong chuỗi chữ của giao diện + mã máy chủ — danh sách chung lib/cau-cam.txt
#           (vui lòng · lỗi chung đứng một mình · thiếu quyền không nêu tên quyền · không hợp lệ không nói cách sửa · tiếng Anh…).
#           Áp mọi kho kể cả HappyLife, TRỪ TERAMI. Bỏ chính tệp danh sách từ cấm của kho (tuCam, cau-cam…).
# Luật 5 (sửa nhanh trên dòng) KHÔNG đọc được từ mã nguồn ⇒ thành phần chung + câu hỏi Reviewer (UI_VN.md §5).
#
# Ngoại lệ có chủ đích:
#   - Tệp THÀNH PHẦN CHUNG mang dấu `ui-vn: thanh-phan-chung` (chú thích bất kỳ) ⇒ bỏ luật 1 và 4 cho tệp đó (nó chính là nơi bọc ô gốc).
#   - Một dòng mang `ui-vn-ok: <lý do>` (lý do không rỗng) ⇒ bỏ dòng đó, in ra để Reviewer thấy. `ui-vn-ok:` trống lý do ⇒ vi phạm.
#   - Tệp `.ui-vn-ignore` ở gốc repo: màn kỹ thuật (công cụ dev) — mỗi dòng `<biểu thức đường dẫn>  # <lý do>`; thiếu lý do ⇒ vi phạm.
# Phạm vi (anh Châu quyết 31/10/2026, chat, phương án 2a): tệp `.ui-vn-pham-vi` ở gốc repo, dòng đầu `dong-moi  # <lý do>`
#   (hoặc biến GATE_UI_VN_PHAM_VI) ⇒ ở chế độ repo chỉ báo dòng THÊM/SỬA so với nhánh gốc (--base); mã cũ là nợ, sửa khi chạm màn.
#   Thiếu lý do ⇒ vi phạm. Mặc định toan-bo (repo mới, EHB-SM). Chế độ fixture luôn toan-bo.
# Giới hạn (ghi trong sổ): đọc chữ trong mã, không chạy giao diện — mã máy lấy từ dữ liệu lúc chạy (key tham số từ API) chỉ bắt được bằng
# bài e2e quét chữ trên màn (handbook templates/ui-vn/machine-codes.ts).
UIVN_LIB="$(cd "$(dirname "$0")" && pwd)/lib"  # nhớ đường tuyệt đối TRƯỚC khi gate_init đổi thư mục (--root)
source "$(dirname "$0")/lib/gate.sh" || exit 2  # thư viện vắng mặt ⇒ BROKEN, không chạy tiếp
gate_init "ui-vn-conventions" "$@"
gate_require_tool xargs; gate_require_tool comm

files="$(gate_files | grep -E '\.(tsx|jsx|vue|svelte|astro|html)$' \
  | grep -vE '(^|/)(node_modules|dist|build|\.next|coverage|vendor|fixtures|__tests__|tests?|e2e)/' \
  | grep -vE '\.(test|spec|stories)\.[a-z]+$')"
# .ui-vn-ignore (gốc repo): màn KỸ THUẬT không dành cho người dùng nghiệp vụ (công cụ dev, bảng điều khiển API…).
# Mỗi dòng: `<biểu thức đường dẫn, grep -E>  # <lý do>` — thiếu lý do ⇒ vi phạm (bỏ qua phải thành văn).
if [ -f .ui-vn-ignore ]; then
  n=0
  while IFS= read -r l; do
    n=$((n + 1)); l="$(printf '%s' "$l" | tr -d '\r')"
    case "$l" in ''|'#'*) continue ;; esac
    pat="$(printf '%s' "${l%%#*}" | sed -E 's/[[:space:]]+$//')"; why="$(printf '%s' "${l#*#}" | sed -E 's/^[[:space:]]+//')"
    if [ "$pat" = "$l" ] || [ -z "$why" ] || [ -z "$pat" ]; then gate_violation ".ui-vn-ignore:$n — thiếu '# lý do': $l"; continue; fi
    files="$(printf '%s\n' "$files" | grep -vE -- "$pat")"
    gate_note "bỏ qua theo .ui-vn-ignore: $pat — $why"
  done < .ui-vn-ignore
fi
files_cau="$files"   # câu cấm luật 21 áp cả HappyLife (anh Châu 16/12/2026) ⇒ giữ danh sách giao diện trước khi CHI_MAY_CHU xoá
# GATE_UI_VN_CHI_MAY_CHU=1 ⇒ chỉ chạy phần câu lỗi máy chủ, bỏ luật giao diện (anh Châu quyết 27/11/2026, 2a: TERAMI + HappyLife áp riêng
# phần câu lỗi; các luật UI khác chưa áp cho hai kho này — quyết 25/11/2026).
[ "${GATE_UI_VN_CHI_MAY_CHU:-0}" = 1 ] && { files=""; gate_note "chế độ chỉ câu lỗi máy chủ (GATE_UI_VN_CHI_MAY_CHU=1) — bỏ luật giao diện"; }
# Luật 2 phía máy chủ (anh Châu quyết 27/11/2026): tệp mã máy chủ / SQL có câu người dùng đọc.
sfiles="$(gate_files | grep -E '\.(sql|rs|ts|tsx|js|mjs|py|go|kt|java|cs|php)$' \
  | grep -vE '(^|/)(node_modules|dist|build|\.next|coverage|vendor|fixtures|__tests__|tests?|e2e|docs|\.sqlx|scripts|tooling|tools|\.claude|\.github)/' \
  | grep -vE '(\.min\.(js|mjs)|\.(test|spec|stories|d)\.[a-z]+|_test\.(rs|go|py))$')"
if [ -n "$sfiles" ] && [ -f .ui-vn-ignore ]; then
  while IFS= read -r l; do l="$(printf '%s' "$l" | tr -d '\r')"; case "$l" in ''|'#'*) continue ;; esac
    pat="$(printf '%s' "${l%%#*}" | sed -E 's/[[:space:]]+$//')"; [ -n "$pat" ] && [ "$pat" != "$l" ] && sfiles="$(printf '%s\n' "$sfiles" | grep -vE -- "$pat")"
  done < .ui-vn-ignore
fi
if [ -z "$files" ] && [ -z "$sfiles" ] && [ -z "$files_cau" ]; then
  gate_note "không có tệp giao diện (.tsx .jsx .vue .svelte .astro .html ngoài test/build) hay mã máy chủ"
  gate_finish
fi
gate_note "quét $(printf '%s\n' "$files" | grep -c . | tr -d ' ') tệp giao diện · $(printf '%s\n' "$sfiles" | grep -c . | tr -d ' ') tệp mã máy chủ"

# Mỗi luật: nhãn | biểu thức (grep -E) | áp cả tệp thành phần chung? (1 = có)
rules="$(cat <<'EOF'
luật 1 — ô số gốc (không có dấu chấm hàng nghìn); dùng ô số chung|type[[:space:]]*=[[:space:]]*[{]?[[:space:]]*["'`]number["'`]|0
luật 1 — inputMode số tự làm; dùng ô số chung|input[Mm]ode[[:space:]]*=[[:space:]]*[{]?[[:space:]]*["'`](numeric|decimal)["'`]|0
luật 2 — mã máy SNAKE_CASE trong chữ hiện ra; hiện tên tiếng Việt|>([^<>{}]*[^A-Za-z0-9_<>{}])?[A-Z][A-Z0-9]*(_[A-Z0-9]+)+([^A-Za-z0-9_][^<>{}]*)?<|1
luật 2 — hiện id/uuid/key/mã lỗi lên màn; hiện tên hoặc mã nghiệp vụ|(^|[^=$])[{][[:space:]]*[A-Za-z_$][A-Za-z0-9_$.?]*[.](id|uuid|key)[[:space:]]*[}]|1
luật 2 — hiện mã lỗi kỹ thuật lên màn; hiện câu tiếng Việt|(^|[^=$])[{][[:space:]]*(err|error|e|ex)[.?]*[.](code|name|stack)[[:space:]]*[}]|1
luật 3 — giới hạn của máy hiện ra (chỉ hiện giới hạn nghiệp vụ)|(^|[^=$])[{][^{}]*MAX_(SAFE_INTEGER|VALUE)[^{}]*[}][^;]*<|9[., ]?007[., ]?199[., ]?254[., ]?740[., ]?99[12]|2[., ]?147[., ]?483[., ]?647|1
luật 4 — ô ngày/giờ gốc (hiện theo ngôn ngữ máy); dùng ô ngày chung dd/mm/yyyy|type[[:space:]]*=[[:space:]]*[{]?[[:space:]]*["'`](date|datetime-local|month|week|time)["'`]|0
luật 4 — ngày theo ngôn ngữ máy/kiểu Mỹ; dùng hàm định dạng dd/mm/yyyy|toLocale(Date)?String[(][[:space:]]*([)]|["'`]en)|1
luật 4 — chuỗi định dạng ngày kiểu Mỹ|["'`](MM/DD/YYYY|mm/dd/yyyy|MM/dd/yyyy|M/d/yyyy)["'`]|1
EOF
)"

tmp="$(mktemp -d)"; trap 'rm -rf "$GATE_VFILE" "$tmp"' EXIT
pham_vi="${GATE_UI_VN_PHAM_VI:-}"
if [ -z "$pham_vi" ] && [ -f .ui-vn-pham-vi ] && gate_repo_mode; then
  l="$(head -1 .ui-vn-pham-vi | tr -d '
')"; pham_vi="$(printf '%s' "${l%%#*}" | tr -d '[:space:]')"
  case "$l" in *'#'*[![:space:]]*) gate_note ".ui-vn-pham-vi: $l" ;; *) gate_violation ".ui-vn-pham-vi — thiếu '# lý do': $l" ;; esac
fi
pham_vi="${pham_vi:-toan-bo}"
case "$pham_vi" in toan-bo|dong-moi) ;; *) gate_broken "GATE_UI_VN_PHAM_VI='$pham_vi' — chỉ nhận toan-bo | dong-moi" ;; esac
if [ "$pham_vi" = dong-moi ] && gate_repo_mode; then
  git rev-parse -q --verify "$GATE_BASE_REF^{commit}" >/dev/null || gate_broken "dong-moi cần nhánh gốc '$GATE_BASE_REF' (thiếu lịch sử? fetch-depth: 0)"
  # Dòng thêm/sửa: "tệp:số_dòng" theo phía mới của diff (-U0).
  git diff -U0 --no-color "$GATE_BASE_REF" -- . | awk '
    /^\+\+\+ b\//{f=substr($0,7); next}
    /^@@/{ split($3,a,","); st=substr(a[1],2)+0; n=(a[2]=="")?1:a[2]+0; for(i=0;i<n;i++) print f":"(st+i) }' > "$tmp/moi"
  gate_note "phạm vi dong-moi: chỉ dòng thêm/sửa so với $GATE_BASE_REF ($(wc -l < "$tmp/moi" | tr -d ' ') dòng)"
fi
printf '%s\n' "$files" | grep . > "$tmp/all"
# Tệp thành phần chung (bỏ luật 1, 4 cho tệp đó). Mỗi luật chạy MỘT grep trên cả danh sách (nhanh cả trên Windows).
tr '\n' '\0' < "$tmp/all" | xargs -0 -r grep -l 'ui-vn: thanh-phan-chung' | LC_ALL=C sort > "$tmp/shared"
LC_ALL=C sort "$tmp/all" | LC_ALL=C comm -23 - "$tmp/shared" > "$tmp/plain"

printf '%s\n' "$rules" | while IFS= read -r rule; do
  [ -n "$rule" ] || continue
  label="${rule%%|*}"; rest="${rule#*|}"; all="${rest##*|}"; re="${rest%|*}"
  list="$tmp/all"; [ "$all" = 0 ] && list="$tmp/plain"
  [ -s "$list" ] || continue
  tr '\n' '\0' < "$list" | xargs -0 grep -nHE -- "$re" 2>/dev/null | tr -d '\r' | while IFS= read -r hit; do
    f="${hit%%:*}"; rest2="${hit#*:}"; line="${rest2%%:*}"; text="${rest2#*:}"
    case "$text" in
      *'ui-vn-ok:'*)  # có lý do ⇒ ghi để Reviewer soát; trống lý do ⇒ khối dưới báo (một lần)
        reason="$(printf '%s' "$text" | sed -E 's/.*ui-vn-ok:[[:space:]]*//; s/[[:space:]]*(\*\/|-->|\}).*$//')"
        [ -n "$reason" ] && printf '%s:%s — %s\n' "$f" "$line" "$reason" >> "$tmp/ok"
        continue ;;
    esac
    if [ -f "$tmp/moi" ] && ! grep -qxF -- "$f:$line" "$tmp/moi"; then echo x >> "$tmp/cu"; continue; fi
    gate_violation "$f:$line — $label: $(printf '%s' "$text" | sed -E 's/^[[:space:]]+//' | cut -c1-120)"
  done
done
# Luật 2 — câu người dùng đọc (lỗi, thông báo) do MÁY CHỦ soạn mà lẫn mã nội bộ (mã quyền a.b_c, tên hàm(), tên_biến, (tên-lệnh)).
# anh Châu quyết 27/11/2026 (chat): "thông báo lỗi phải rõ nghĩa cho người dùng" — vd "mã quyền knowledge.hr_unlock chỉ cấp bằng lệnh
# vận hành có nhật ký (cap-quyen-van-hanh)". Mã để trong nhật ký máy chủ; câu cho người đọc nói sai gì + làm gì tiếp (UI_VN luật 2, 17).
if [ -n "$sfiles" ]; then
  printf '%s\n' "$sfiles" | grep . | tr '\n' '\0' | LC_ALL=C xargs -0 -r awk -f "$UIVN_LIB/loi-may-chu.awk" \
    | while IFS="$(printf '\t')" read -r f line ma cau; do
      if [ -f "$tmp/moi" ] && ! grep -qxF -- "$f:$line" "$tmp/moi"; then echo x >> "$tmp/cu"; continue; fi
      gate_violation "$f:$line — luật 2 — câu người dùng đọc lẫn mã nội bộ '$ma'; viết lời thường, mã để trong nhật ký: $cau"
    done
fi
# Luật 17 + 21 — CÂU CẤM (bảng 21.9; anh Châu quyết 16/12/2026, duyệt 18/12/2026). Một danh sách chung lib/cau-cam.txt.
# Áp mọi dự án kể cả HappyLife, TRỪ TERAMI (anh nêu). Chỉ quét chuỗi chữ + chữ giữa thẻ; "đứng một mình" = cả chuỗi chỉ có câu đó.
repo_ten="${GITHUB_REPOSITORY:-$(git remote get-url origin 2>/dev/null)}"
case "$repo_ten" in *[Tt][Ee][Rr][Aa][Mm][Ii]*) gate_note "câu cấm luật 21: bỏ qua TERAMI (anh Châu: mọi dự án trừ TERAMI)" ;;
  *) printf '%s\n%s\n' "$files_cau" "$sfiles" | grep . | grep -viE '(tu-?cam|cau-?cam|banned|forbidden-?words)[^/]*$' | LC_ALL=C sort -u > "$tmp/cau"  # bỏ chính tệp danh sách từ cấm của kho
     if [ -s "$tmp/cau" ]; then
       tr '\n' '\0' < "$tmp/cau" | LC_ALL=C xargs -0 -r awk -f "$UIVN_LIB/cau-cam.awk" "$UIVN_LIB/cau-cam.txt" \
         | while IFS="$(printf '\t')" read -r f line nhan cau; do
           if [ -f "$tmp/moi" ] && ! grep -qxF -- "$f:$line" "$tmp/moi"; then echo x >> "$tmp/cu"; continue; fi
           gate_violation "$f:$line — luật 21 câu cấm — $nhan: \"$cau\""
         done
     fi ;;
esac
[ -s "$tmp/cu" ] && gate_note "nợ cũ (ngoài dòng thêm/sửa, không chặn): $(wc -l < "$tmp/cu" | tr -d ' ') chỗ"
# ui-vn-ok: trống lý do ở BẤT KỲ dòng nào ⇒ vi phạm — ngoại lệ phải thành văn.
tr '\n' '\0' < "$tmp/all" | xargs -0 -r grep -nHE 'ui-vn-ok:[[:space:]]*($|\*/|-->|[}])' 2>/dev/null | while IFS= read -r hit; do
  f="${hit%%:*}"; rest2="${hit#*:}"
  gate_violation "$f:${rest2%%:*} — ui-vn-ok: thiếu lý do"
done
if [ -s "$tmp/ok" ]; then
  gate_note "ngoại lệ có lý do (ui-vn-ok), Reviewer soát:"
  sort -u "$tmp/ok" | while IFS= read -r l; do gate_note "  $l"; done
fi
gate_finish
