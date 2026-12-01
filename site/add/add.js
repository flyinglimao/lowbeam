// The plan lives after "#", which the browser never sends to the server.
// The only thing done with it is appending it to a fixed lowbeam:// prefix; the app validates it.
(function () {
  var text = {
    zh: ['用 Lowbeam 加入這個流量方案。', '用 Lowbeam 開啟', '這個連結不完整。', '還沒有 App？安裝後，再點一次原本的連結。', '下載 Lowbeam'],
    ja: ['この通信量プランを Lowbeam に追加します。', 'Lowbeam で開く', 'このリンクは不完全です。', 'アプリがない場合は、インストール後に元のリンクをもう一度開いてください。', 'Lowbeam をダウンロード']
  };
  var lang = (navigator.language || 'en').slice(0, 2);
  if (text[lang]) {
    document.documentElement.lang = lang === 'zh' ? 'zh-Hant' : lang;
    ['intro', 'open', 'broken', 'install', 'download'].forEach(function (id, i) {
      document.getElementById(id).textContent = text[lang][i];
    });
  }
  var open = document.getElementById('open');
  if (/^#v=1&/.test(location.hash)) {
    open.href = 'lowbeam://add' + location.hash;
  } else {
    open.hidden = true;
    document.getElementById('intro').hidden = true;
    document.getElementById('broken').hidden = false;
  }
})();
