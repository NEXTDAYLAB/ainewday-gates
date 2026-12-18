# Đọc danh sách câu cấm (FILENAME đầu = cau-cam.txt), rồi quét tệp: lấy CHUỖI CHỮ ('…' "…" `…`) và chữ giữa thẻ >…< trên từng dòng,
# so từng câu cấm (không phân biệt hoa thường). In: tệp<TAB>dòng<TAB>nhãn<TAB>chuỗi. Bỏ dòng chú thích + dòng có ui-vn-ok:.
# Biến: UI=1 khi tệp là tệp giao diện (áp cả câu phạm vi "ui").
function tolow(s,   t) {  # chạy LC_ALL=C: tolower chỉ đổi ASCII ⇒ đổi tay chữ hoa tiếng Việt hay đứng đầu câu
  t = tolower(s); gsub(/Đ/, "đ", t); gsub(/Ú/, "ú", t); gsub(/Ô/, "ô", t); gsub(/Ơ/, "ơ", t); gsub(/Ư/, "ư", t)
  gsub(/Â/, "â", t); gsub(/Ă/, "ă", t); gsub(/Ê/, "ê", t); gsub(/Á/, "á", t); gsub(/À/, "à", t); gsub(/Ấ/, "ấ", t)
  return t }
FNR == NR {
  if ($0 ~ /^#/ || $0 !~ /\|/) next
  n++; split($0, p, "|"); pv[n] = p[1]; nh[n] = p[2]; re[n] = tolow(substr($0, length(p[1]) + length(p[2]) + 3)); next
}
FNR == 1 { ui = (FILENAME ~ /\.(tsx|jsx|vue|svelte|astro|html)$/) }
/ui-vn-ok:/ { next }
/^[[:space:]]*(\/\/|#|--|\*|\/\*)/ { next }
{
  line = $0; m = 0
  # chuỗi trong nháy
  while (match(line, /"[^"]*"|'[^']*'|`[^`]*`|>[^<>{}]+</)) {
    s = substr(line, RSTART + 1, RLENGTH - 2); line = substr(line, RSTART + RLENGTH)
    if (length(s) < 2) continue
    ls = tolow(s)
    for (i = 1; i <= n; i++) {
      if (pv[i] == "ui" && !ui) continue
      if (ls ~ re[i]) { printf "%s\t%d\t%s\t%s\n", FILENAME, FNR, nh[i], substr(s, 1, 90); break }
    }
  }
}
