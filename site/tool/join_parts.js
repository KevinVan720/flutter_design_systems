    // Flutter's loader calls this with the addresses of the parts of code a look needs. join_parts.dart has put the small
    // ones into files of many: main.dart.js_<look>.part.js, and one that all looks share.
    {
      const alone = new Set(ALONE);
      const shared = new Set(SHARED);
      const coming = {};
      self.dartDeferredLibraryMultiLoader = (parts, loaded, failed, look) => {
        const files = new Set(parts.map(part => part.replace(/_(\d+)(\.part\.js)/, (name, number, end) =>
          alone.has(+number) ? name : `_${shared.has(+number) ? 'shared' : look}${end}`)));
        Promise.all([...files].map(file => coming[file] ??= new Promise((done, fail) => {
          const script = document.createElement('script');
          script.src = file;
          script.onload = done;
          script.onerror = () => fail(new Error(`${file} did not load`));
          document.head.append(script);
        }).finally(() => delete coming[file]))).then(() => loaded(), failed);
      };
    }
