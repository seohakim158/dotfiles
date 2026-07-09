from qutebrowser.api import cmdutils

c.content.blocking.method = "adblock"

fulladblocklist = [
    "https://easylist.to/easylist/easylist.txt",
    "https://easylist.to/easylist/easyprivacy.txt",
    "https://easylist.to/easylist/fanboy-social.txt",
    "https://secure.fanboy.co.nz/fanboy-annoyance.txt",
    "https://easylist-downloads.adblockplus.org/abp-filters-anti-cv.txt",
    "https://pgl.yoyo.org/adservers/serverlist.php?showintro=0;hostformat=hosts",
    "https://github.com/uBlockOrigin/uAssets/raw/master/filters/legacy.txt",
    "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters.txt",
    "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2020.txt",
    "https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters-2021.txt",
    "https://github.com/uBlockOrigin/uAssets/raw/master/filters/badware.txt",
    "https://github.com/uBlockOrigin/uAssets/raw/master/filters/privacy.txt",
    "https://github.com/uBlockOrigin/uAssets/raw/master/filters/badlists.txt",
    "https://github.com/uBlockOrigin/uAssets/raw/master/filters/annoyances.txt",
    "https://github.com/uBlockOrigin/uAssets/raw/master/filters/resource-abuse.txt",
    "https://www.i-dont-care-about-cookies.eu/abp/",
    "https://secure.fanboy.co.nz/fanboy-cookiemonster.txt",
    "https://github.com/uBlockOrigin/uAssets/raw/master/filters/unbreak.txt",
]

c.content.blocking.adblock.lists = fulladblocklist

try:
    @cmdutils.register(name="adblock-toggle")
    @cmdutils.argument("start", flag="1")
    @cmdutils.argument("stop", flag="0")
    @cmdutils.argument("toggle", flag="t")
    @cmdutils.argument("silent", flag="s")
    def adblock(
        start: bool = False,
        stop: bool = False,
        toggle: bool = False,
        silent: bool = False,
    ):
        from qutebrowser.utils import message

        if (start and stop) or (toggle and (start or stop)):
            message.error("Contradictory flags active at once.")
            return

        if start:
            enabled = True
        elif stop:
            enabled = False
        else:
            enabled = not config.get("content.blocking.enabled")

        config.set("content.blocking.enabled", enabled)

        if not silent:
            message.info(
                "Ad-blocking enabled" if enabled else "Ad-blocking disabled"
            )

except ValueError:
    pass
