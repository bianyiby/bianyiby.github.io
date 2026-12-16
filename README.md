# Yi Bian · 个人主页

[浏览主页](https://bianyiby.github.io/) · [论文列表](https://bianyiby.github.io/publications/) · [计时器](https://bianyiby.github.io/elapsed/)

本站使用 Jekyll 和 Jekyll Scholar。个人资料、导航、新闻、教育经历、项目、学生和刊会信息位于 `_data/`，论文书目位于 `_bibliography/papers.bib`。首页使用 `_includes/sections/` 中的栏目模板。

## 本地预览

安装 Ruby 3.3 和 Bundler，在项目根目录运行以下命令。

```bash
bundle install
bash run_server.sh --port 4002
```

浏览器打开 [本地主页](http://127.0.0.1:4002/)。更新 `main` 后，GitHub Actions 检查数据、构建网页，并将生成的静态站点部署到 GitHub Pages。

主页基于 [AcadHomepage](https://github.com/RayeRen/acad-homepage.github.io)，沿用原项目的 [MIT 许可](LICENSE)、Font Awesome、Academicons 及 Minimal Mistakes 和 Academic Pages 的相关设计。
