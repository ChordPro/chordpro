# Packager settings for ChordPro/WxChordPro.

--lib=../../CPAN
--lib=../../lib
--lib=../../lib/ChordPro/lib
--lib=../common

--cachedeps=chordpro.pp.deps

# Since not all modules are statically required, enumerate.
--module=ChordPro_Bundle

# Same for PerlIO
--module=PerlIO
--module=PerlIO::encoding

# Same for Ref::Util
--module=Ref::Util
--module=Ref::Util::XS

# Same for Text::Layout
--module=HarfBuzz::Shaper

# Same for String::Interpolate::Named
--module=String::Interpolate::Named

# Same for File::LoadLines
--module=File::LoadLines

# Same for Object::Pad
--module=Object::Pad
--module=XS::Parse::Keyword
--module=XS::Parse::Sublike

# Same for JavaScript::QuickJS
--module=JavaScript::QuickJS
--module=JavaScript::QuickJS::Function
--module=JavaScript::QuickJS::Date
--module=JavaScript::QuickJS::RegExp

# Same for Data::Printer
--module=Data::Printer
--module=Data::Printer::Theme::Material
--module=Data::Printer::Theme::Zellner

# Resources.
--addfile=../../lib/ChordPro/res;res

# Filtering
#--modfilter=Null=Config\.pm$
--modfilter=Null
