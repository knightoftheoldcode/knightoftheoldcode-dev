import "$styles/index.css"
import "./copy-code.js"

// Import all JavaScript & CSS files from src/_components
// biome-ignore lint/correctness/noUnusedImports: the glob import is what bundles the files
import components from "$components/**/*.{js,jsx,js.rb,css}"
