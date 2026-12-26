// laat node dezelfde korte namen gebruiken als de importmap in index.php
import { registerHooks } from 'node:module';
registerHooks({ resolve: (n, c, v) => ['level', 'sim', 'stuiter', 'doelen'].includes(n) ? v(new URL('../js/' + n + '.js', import.meta.url).href, c) : v(n, c) });
