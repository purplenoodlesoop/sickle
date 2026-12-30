"use strict";

// GeckoView tells Android of a form only once it has a password in it. Here also of one that asks for the
// user name alone, with the password on the next page, and of a field that came into the form later.
// This runs in every process with pages, so nothing in it may throw into one.
try {
  const { GeckoViewAutoFillChild } = ChromeUtils.importESModule(
    "resource:///actors/GeckoViewAutoFillChild.sys.mjs",
  );
  const { LoginManagerChild } = ChromeUtils.importESModule("resource://gre/modules/LoginManagerChild.sys.mjs");
  const { FormLikeFactory } = ChromeUtils.importESModule("resource://gre/modules/FormLikeFactory.sys.mjs");

  const isLogin = (field) => {
    if (!field.documentGlobal.HTMLInputElement.isInstance(field)) return false;
    if (field.type === "password") return true;
    if (field.getAutocompleteInfo()?.fieldName === "username") return true;
    const [name] = LoginManagerChild.forWindow(field.documentGlobal)
      .stateForDocument(field.ownerDocument)
      .getUserNameAndPasswordFields(field);
    return name === field;
  };

  const page = GeckoViewAutoFillChild.prototype;
  if (!page.isLogin) {
    const { onFocus } = page;
    page.isLogin = isLogin;
    page.onFocus = function (field) {
      try {
        if (field && !this._autofillInfos?.has(field) && isLogin(field)) {
          this.addElement(
            field.form ? FormLikeFactory.createFromForm(field.form) : FormLikeFactory.createFromField(field),
          ).catch(Cu.reportError);
        }
      } catch (error) {
        Cu.reportError(error);
      }
      onFocus.call(this, field);
    };
  }
} catch (error) {
  Cu.reportError(error);
}
