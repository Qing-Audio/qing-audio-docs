project = 'Qing Audio 项目文档'
copyright = '2026, Qing Audio'
author = 'Qing Audio'
release = '2026.12'
version = release
language = 'zh_CN'

extensions = [
    "sphinx_inline_tabs",
    "sphinxext.opengraph",
    'sphinx_copybutton',
    'myst_parser',
    'sphinx.ext.githubpages',
    'sphinx_design',
]

myst_enable_extensions = [
    "amsmath",
    "colon_fence",
    "deflist",
    "dollarmath",
    "fieldlist",
    "html_admonition",
    "html_image",
    "linkify",
    "replacements",
    "smartquotes",
    "strikethrough",
    "substitution",
    "tasklist",
]

source_suffix = {
    '.rst': 'restructuredtext',
    '.txt': 'markdown',
    '.md': 'markdown',
    '': 'markdown',
}

templates_path = ['_templates']
exclude_patterns = [
    '_build', 'build', 'Thumbs.db',
    '.gitignore', '.gitattributes', '.git', 'Makefile',
    '*.py', '*.bat', '*.sh', 'LICENSE',
    'requirements.txt', '*venv',
    '.DS_Store', '._*',
    '_static/**', '_templates/**',
]

html_theme = 'furo'
html_static_path = ['_static']
html_title = "Qing Audio"
html_last_updated_fmt = ''
html_css_files = [
    "footer.css",
    "version-language-selector.css",
    "print-expand.css",
]
html_js_files = [
    "print-expand.js",
]
html_theme_options = {
    "source_repository": "https://github.com/Qing-Audio/qing-audio-docs",
    "source_branch": "main",
    "source_directory": "docs/source_zh_CN/",
    "navigation_with_keys": True,
}
highlight_language = 'text'
ogp_site_url = 'https://qing-audio.github.io/qing-audio-docs/zh_CN/'
ogp_site_name = 'Qing Audio'
ogp_use_first_image = True
epub_exclude_files = ['search.html']
