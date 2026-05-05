const marked = require('marked');
let text = "$x_1$ and $y_2$";
console.log(marked.parse(text));
