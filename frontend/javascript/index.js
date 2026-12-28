import "$styles/index.css"
import "$styles/syntax-highlighting.css"

// Import all JavaScript & CSS files from src/_components
// biome-ignore lint/correctness/noUnusedImports: the glob import is what bundles the files
import components from "$components/**/*.{js,jsx,js.rb,css}"
