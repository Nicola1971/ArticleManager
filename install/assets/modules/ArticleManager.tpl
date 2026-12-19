/**
 * Article Manager
 *
 * Manage Blog Posts and more: sortable and searchable table of resources based on DocLister
 *
 * @category	module
 * @version     3.0
 * @author      Author: Nicola Lambathakis http://www.tattoocms.it/
 * @icon        fa fa-pencil
 * @internal	@modx_category Manager
 * @internal    @installset base, sample
 * @lastupdate  19-12-2026
 * @internal    @properties &ArticleModuleTitle=Module Title:;string;;;leave empty for the default (translated) title &ArticleModuleIcon=Module title icon:;string;fa-pencil &ParentFolder=Parent folder(s):;string;0;;comma separated ids &dittolevel=Depth:;string;3 &ListItems=Max items in List:;string;all;;all or a number &hideFolders=Hide Folders:;menu;yes,no;yes &showPublishedOnly=Show Published Only:;menu;yes,no;yes;;no = show also unpublished and deleted resources &DLFilter=DL Filter:;string;;;DocLister filters parameter (optional), ie: AND(tv:price:>:10) &orderBy=Order by:;menu;createdon,publishedon,editedon,pub_date,menuindex,pagetitle,id;createdon &orderDir=Order direction:;menu;DESC,ASC;DESC &tablefields=Columns (fields and TVs):;string;[+pagetitle+],[+longtitle+],[+description+],[+createdon+] &tableheading=Columns headings:;string;Page Title,Long Title,Description,Date &maxChars=Max characters in columns:;string;120;;0 = no limit &dateFormat=Date format:;string;d-m-Y H:i;;PHP date() format for createdon, editedon, publishedon, pub_date, unpub_date &showStatus=Show Status Column:;menu;yes,no;yes &EnableImage=Show Image:;menu;no,yes;no &imageTV=Image TV:;string;image;;image tv name &usePhpThumb=Thumbnails with phpthumb:;menu;no,yes;no;;requires the phpthumb snippet &EnablePreview=Preview Button:;menu;yes,no;yes &EnableDelete=Delete Button:;menu;yes,no;yes &EnablePopup=Edit in modal:;menu;no,yes;no;;edit and create resources in the Evo modal window &ShowButtonsLabel=Show Buttons Label:;menu;no,yes;no &EnableNewResource=Create Resource Button:;menu;yes,no;yes &EnableCreateLinks=Create Links Button:;menu;yes,no;yes &EnableMedia=Images and Files Buttons:;menu;yes,no;yes &exportButtons=Export buttons:;string;csv,excel,pdf,print;;csv, excel, pdf, print (empty = no export) &pageLength=Rows per page:;menu;10,25,50,100;25 &editTitle=Edit Title:;string;;;empty = translated default &previewTitle=Preview Title:;string;;;empty = translated default &deleteTitle=Delete Title:;string;;;empty = translated default &NewResourceTitle=New Resource Title:;string;;;empty = translated default &CreateResourceHereTitle=Create Resource Title:;string;;;empty = translated default &CreateLinkHereTitle=Create Link Title:;string;;;empty = translated default &ThumbnailTitle=Image Title:;string;;;empty = translated default &ImageGalleryTitle=Image Gallery Title:;string;;;empty = translated default &FilesGalleryTitle=File Gallery Title:;string;;;empty = translated default
 * @license 	http://www.gnu.org/copyleft/gpl.html GNU Public License (GPL)
 * @documentation Requirements: Evolution CMS 1.4 or later (3.x and 3.5.x supported), PHP 7.4 or later (PHP 8.x supported)
 * @documentation Requires snippets: DocLister (phpthumb optional, for thumbnails)
 * @documentation https://github.com/Nicola1971/ArticleManager/
 * @reportissues https://github.com/Nicola1971/ArticleManager/issues
 */

if (!defined('MODX_BASE_PATH')) { die('What are you doing? Get out of here!'); }

global $modx, $_lang;
$_lang = is_array($_lang ?? null) ? $_lang : array();

// module language (english is always loaded as fallback)
$_AMlang = array();
include(MODX_BASE_PATH . 'assets/modules/ArticleManager/lang/english.php');
$managerLanguage = basename((string)($modx->config['manager_language'] ?? 'english'));
if ($managerLanguage !== 'english' && file_exists(MODX_BASE_PATH . 'assets/modules/ArticleManager/lang/' . $managerLanguage . '.php')) {
    include(MODX_BASE_PATH . 'assets/modules/ArticleManager/lang/' . $managerLanguage . '.php');
}

// helpers
$h = function ($str) {
    return htmlspecialchars((string)$str, ENT_QUOTES, 'UTF-8');
};
// escape for HTML and neutralize Evo tags ([[ ]], [+ +], {{ }}, [* *], [( )]) inside resource values
$safe = function ($str) use ($h) {
    return strtr($h($str), array('[' => '&#91;', ']' => '&#93;', '{' => '&#123;', '}' => '&#125;'));
};
$jsEsc = function ($str) {
    $str = str_replace(array('\r\n', '\n', "\r\n", "\r", "\n"), ' ', (string)$str);
    return addslashes($str);
};
// option value or translated default
$opt = function ($value, $langKey) use ($_AMlang) {
    $value = trim((string)$value);
    return ($value !== '') ? $value : ($_AMlang[$langKey] ?? $langKey);
};
$yes = function ($value) {
    return strtolower(trim((string)$value)) === 'yes';
};

// module options (defaults for every property: no PHP 8 "Undefined variable" warnings)
$ArticleModuleTitle = $opt($ArticleModuleTitle ?? '', 'module_title');
$ArticleModuleIcon  = preg_replace('/[^a-zA-Z0-9_\- ]/', '', trim((string)($ArticleModuleIcon ?? 'fa-pencil')));
$ParentFolder       = trim((string)($ParentFolder ?? '0'));
$dittolevel         = (string)(int)($dittolevel ?? 3);
$ListItems          = trim((string)($ListItems ?? 'all'));
$hideFolders        = (string)($hideFolders ?? 'yes');
$showPublishedOnly  = (string)($showPublishedOnly ?? 'yes');
$DLFilter           = trim((string)($DLFilter ?? ''));
$orderBy            = trim((string)($orderBy ?? 'createdon'));
$orderDir           = strtoupper(trim((string)($orderDir ?? 'DESC')));
$tablefields        = (string)($tablefields ?? '[+pagetitle+],[+longtitle+],[+description+],[+createdon+]');
$tableheading       = (string)($tableheading ?? 'Page Title,Long Title,Description,Date');
$maxChars           = (int)($maxChars ?? 120);
$dateFormat         = trim((string)($dateFormat ?? 'd-m-Y H:i'));
$showStatus         = (string)($showStatus ?? 'yes');
$EnableImage        = (string)($EnableImage ?? 'no');
$imageTV            = trim(str_replace(array('[+', '+]'), '', (string)($imageTV ?? 'image')));
$usePhpThumb        = (string)($usePhpThumb ?? 'no');
$EnablePreview      = (string)($EnablePreview ?? 'yes');
$EnableDelete       = (string)($EnableDelete ?? 'yes');
$EnablePopup        = (string)($EnablePopup ?? 'no');
$ShowButtonsLabel   = (string)($ShowButtonsLabel ?? 'no');
$EnableNewResource  = (string)($EnableNewResource ?? 'yes');
$EnableCreateLinks  = (string)($EnableCreateLinks ?? 'yes');
$EnableMedia        = (string)($EnableMedia ?? 'yes');
$exportButtons      = (string)($exportButtons ?? 'csv,excel,pdf,print');
$pageLength         = (int)($pageLength ?? 25);

$editTitle               = $opt($editTitle ?? '', 'edit');
$previewTitle            = $opt($previewTitle ?? '', 'view');
$deleteTitle             = $opt($deleteTitle ?? '', 'delete');
$NewResourceTitle        = $opt($NewResourceTitle ?? '', 'new_in');
$CreateResourceHereTitle = $opt($CreateResourceHereTitle ?? '', 'create_resource');
$CreateLinkHereTitle     = $opt($CreateLinkHereTitle ?? '', 'create_link');
$ThumbnailTitle          = $opt($ThumbnailTitle ?? '', 'image');
$ImageGalleryTitle       = $opt($ImageGalleryTitle ?? '', 'images');
$FilesGalleryTitle       = $opt($FilesGalleryTitle ?? '', 'files');

if (!in_array($orderBy, array('createdon', 'publishedon', 'editedon', 'pub_date', 'menuindex', 'pagetitle', 'id'), true)) {
    $orderBy = 'createdon';
}
if ($orderDir !== 'ASC') {
    $orderDir = 'DESC';
}
if ($ListItems === '' || (strtolower($ListItems) !== 'all' && (int)$ListItems < 1)) {
    $ListItems = 'all';
}
if (!in_array($pageLength, array(10, 25, 50, 100), true)) {
    $pageLength = 25;
}
if ($dateFormat === '') {
    $dateFormat = 'd-m-Y H:i';
}
if (!preg_match('/^[\w\-.]+$/', $imageTV)) {
    $EnableImage = 'no';
}
$showImage = $yes($EnableImage) && $imageTV !== '';

// permissions
$canEdit   = $modx->hasPermission('edit_document');
$canNew    = $modx->hasPermission('new_document');
$canDelete = $modx->hasPermission('delete_document');
$canMedia  = $modx->hasPermission('file_manager') || $modx->hasPermission('assets_images') || $modx->hasPermission('assets_files');

$module_id  = (int)($_GET['id'] ?? ($_REQUEST['id'] ?? 0));
$storageKey = 'ArticleManager' . $module_id;

// Evo 3.5.8+: manager actions that change content require the CSRF token
$csrfToken = function_exists('csrf_token') ? (string)csrf_token() : '';

$manager_theme = (string)($modx->config['manager_theme'] ?? '');
$baseUrl       = MODX_BASE_URL;
$siteUrl       = MODX_SITE_URL;
$amUrl         = $baseUrl . 'assets/modules/ArticleManager/';
$serverOffset  = (int)($modx->config['server_offset_time'] ?? 0);

// link opened in the Evo modal window (Evo 1.4+), or in the main frame
$link = function ($url, $title, $icon, $content, $class = '', $modal = false) use ($h, $jsEsc) {
    $cls = ($class !== '') ? ' class="' . $class . '"' : '';
    if ($modal) {
        return '<a' . $cls . ' title="' . $h($title) . '" href="javascript:;" onclick="ArticleManagerModal(\'' . $jsEsc($url) . '\',\'' . $h($jsEsc($h(strip_tags($title)))) . '\',\'' . $icon . '\');return false;">' . $content . '</a>';
    }
    return '<a' . $cls . ' target="main" title="' . $h($title) . '" href="' . $url . '">' . $content . '</a>';
};
$useModal = $yes($EnablePopup);
$labels   = $yes($ShowButtonsLabel);

/* ---------------------------------------------------------------
   Header buttons
--------------------------------------------------------------- */
$parents = array_values(array_unique(array_map('intval', array_filter(array_map('trim', explode(',', $ParentFolder)), 'strlen'))));
if (empty($parents)) {
    $parents = array(0);
}
$parentNames = array();
foreach ($parents as $pid) {
    if ($pid === 0) {
        $parentNames[$pid] = 'Root';
        continue;
    }
    $info = $modx->getPageInfo($pid, 0, 'pagetitle');
    $parentNames[$pid] = (is_array($info) && isset($info['pagetitle'])) ? $info['pagetitle'] : 'ID ' . $pid;
}

// a single button, or a dropdown with one item for each parent folder
$parentMenu = function ($action, $icon, $btnTitle, $btnClass) use ($parents, $parentNames, $NewResourceTitle, $link, $useModal, $h) {
    if (count($parents) === 1) {
        $pid = $parents[0];
        return $link('index.php?a=' . $action . '&pid=' . $pid, $btnTitle . ' - ' . $parentNames[$pid], $icon, '<i class="fa ' . $icon . '"></i> ' . $h($btnTitle), 'btn ' . $btnClass, $useModal);
    }
    $items = '';
    foreach ($parents as $pid) {
        $items .= '<li>' . $link('index.php?a=' . $action . '&pid=' . $pid, $btnTitle . ' - ' . $parentNames[$pid], $icon, '<i class="fa ' . $icon . ' fa-fw"></i> ' . $h($NewResourceTitle) . ' ' . $h($parentNames[$pid]), '', $useModal) . '</li>';
    }
    return '<div class="am-dropdown"><button type="button" class="btn ' . $btnClass . ' am-dropdown-toggle"><i class="fa ' . $icon . '"></i> ' . $h($btnTitle) . ' <i class="fa fa-caret-down"></i></button><ul class="am-dropdown-menu">' . $items . '</ul></div>';
};

$navbar = '<button type="button" class="btn btn-secondary" onclick="window.location.reload();" title="' . $h($_AMlang['refresh']) . '"><i class="fa fa-refresh"></i></button> ';
if ($yes($EnableNewResource) && $canNew) {
    $navbar .= $parentMenu(4, 'fa-file-text-o', $CreateResourceHereTitle, 'btn-success') . ' ';
}
if ($yes($EnableCreateLinks) && $canNew) {
    $navbar .= $parentMenu(72, 'fa-link', $CreateLinkHereTitle, 'btn-secondary') . ' ';
}
if ($yes($EnableMedia) && $canMedia) {
    $navbar .= '<a class="btn btn-secondary" href="javascript:;" onclick="ArticleManagerBrowser(\'images\',\'' . $h($jsEsc($ImageGalleryTitle)) . '\');return false;"><i class="fa fa-picture-o"></i> ' . $h($ImageGalleryTitle) . '</a> ';
    $navbar .= '<a class="btn btn-secondary" href="javascript:;" onclick="ArticleManagerBrowser(\'files\',\'' . $h($jsEsc($FilesGalleryTitle)) . '\');return false;"><i class="fa fa-file-pdf-o"></i> ' . $h($FilesGalleryTitle) . '</a> ';
}
if ($modx->hasPermission('edit_module') && $module_id > 0) {
    $navbar .= '<a class="btn btn-secondary" title="' . $h($_lang['settings_config'] ?? $_AMlang['settings']) . '" href="index.php?a=108&id=' . $module_id . '"><i class="fa fa-cog"></i></a>';
}

/* ---------------------------------------------------------------
   Columns
--------------------------------------------------------------- */
$columnTpls = array_values(array_filter(array_map('trim', explode(',', $tablefields)), 'strlen'));
$headings   = array_values(array_map('trim', explode(',', $tableheading)));

$coreFields = array('id', 'type', 'contentType', 'pagetitle', 'longtitle', 'description', 'alias', 'link_attributes', 'published', 'pub_date', 'unpub_date', 'parent', 'isfolder', 'introtext', 'content', 'richtext', 'template', 'menuindex', 'searchable', 'cacheable', 'createdby', 'createdon', 'editedby', 'editedon', 'deleted', 'deletedon', 'deletedby', 'publishedon', 'publishedby', 'menutitle', 'donthit', 'privateweb', 'privatemgr', 'content_dispo', 'hidemenu', 'alias_visible', 'title', 'url');
$dateFields = array('createdon', 'editedon', 'publishedon', 'pub_date', 'unpub_date', 'deletedon');

$tvNames = array();
if ($showImage && !in_array($imageTV, $coreFields, true)) {
    $tvNames[] = $imageTV;
}
$thColumns = '';
foreach ($columnTpls as $i => $tpl) {
    preg_match_all('/\[\+([\w\-.]+)\+\]/', $tpl, $m);
    foreach ($m[1] as $field) {
        if (!in_array($field, $coreFields, true)) {
            $tvNames[] = $field;
        }
    }
    $heading = (isset($headings[$i]) && $headings[$i] !== '') ? $headings[$i] : str_replace(array('[+', '+]'), '', $tpl);
    $thColumns .= '<th>' . $h($heading) . '</th>';
}
$tvNames = array_values(array_unique($tvNames));

$cleanText = function ($value) use ($maxChars) {
    $text = html_entity_decode(strip_tags((string)$value), ENT_QUOTES, 'UTF-8');
    $text = trim(preg_replace('/\s+/u', ' ', $text));
    if ($maxChars > 0) {
        $len = function_exists('mb_strlen') ? mb_strlen($text, 'UTF-8') : strlen($text);
        if ($len > $maxChars) {
            $text = rtrim(function_exists('mb_substr') ? mb_substr($text, 0, $maxChars, 'UTF-8') : substr($text, 0, $maxChars)) . '...';
        }
    }
    return $text;
};

/* ---------------------------------------------------------------
   DocLister row (built in a prepare closure)
--------------------------------------------------------------- */
$statusLabels = array(
    'published'   => $_AMlang['published'],
    'unpublished' => $_AMlang['unpublished'],
    'deleted'     => $_AMlang['deleted'],
);

$prepare = function ($data = array(), $dlModx = null, $DL = null, $extDL = null) use (
    $modx, $columnTpls, $dateFields, $dateFormat, $serverOffset, $cleanText, $safe, $h, $link,
    $showImage, $imageTV, $usePhpThumb, $yes, $siteUrl, $baseUrl, $statusLabels, $showStatus,
    $canEdit, $canDelete, $EnablePreview, $EnableDelete, $useModal, $labels,
    $editTitle, $previewTitle, $deleteTitle, $_AMlang
) {
    $id        = (int)($data['id'] ?? 0);
    $deleted   = (int)($data['deleted'] ?? 0) === 1;
    $published = (int)($data['published'] ?? 0) === 1;
    $status    = $deleted ? 'deleted' : ($published ? 'published' : 'unpublished');
    $title     = (string)($data['pagetitle'] ?? '');

    $row = '<tr id="am-' . $id . '" data-id="' . $id . '" class="am-' . $status . '">';
    $row .= '<td class="am-id">' . $id . '</td>';

    // image
    if ($showImage) {
        $img = trim((string)($data[$imageTV] ?? ''));
        $cell = '';
        if ($img !== '' && !preg_match('#^(javascript|data):#i', $img)) {
            if ($yes($usePhpThumb)) {
                $thumb = (string)$modx->runSnippet('phpthumb', array('input' => $img, 'options' => 'w=140,h=80,q=70,zc=C'));
                $img = ($thumb !== '') ? $thumb : $img;
            }
            $src = preg_match('#^(https?:)?//#i', $img) ? $img : $baseUrl . ltrim($img, '/');
            $cell = '<img class="am-thumb" src="' . $safe($src) . '" alt="' . $safe($title) . '" loading="lazy">';
        }
        $row .= '<td class="am-image">' . $cell . '</td>';
    }

    // configured columns
    foreach ($columnTpls as $tpl) {
        $order = '';
        if (preg_match('/^\[\+([\w\-.]+)\+\]$/', $tpl, $single)) {
            $field = $single[1];
            $value = $data[$field] ?? '';
            if (in_array($field, $dateFields, true)) {
                $ts = (int)$value;
                $order = ' data-order="' . $ts . '"';
                $text = ($ts > 0) ? $safe(date($dateFormat, $ts + $serverOffset)) : '';
            } else {
                if (is_string($value) && preg_match('/^\d{2}-\d{2}-\d{4}( \d{2}:\d{2}(:\d{2})?)?$/', trim($value))) {
                    $ts = strtotime(trim($value));
                    $order = ($ts !== false) ? ' data-order="' . (int)$ts . '"' : '';
                }
                $text = $safe($cleanText($value));
            }
            if ($field === 'pagetitle' && $canEdit) {
                $text = $link('index.php?a=27&id=' . $id, $editTitle, 'fa-pencil-square-o', $text, 'am-title', $useModal);
                if (($data['type'] ?? '') === 'reference') {
                    $text .= ' <i class="fa fa-link am-weblink"></i>';
                }
            }
        } else {
            // free template, ie: [+pagetitle+] - [+longtitle+]
            $text = $safe(preg_replace_callback('/\[\+([\w\-.]+)\+\]/', function ($mm) use ($data, $cleanText) {
                return $cleanText($data[$mm[1]] ?? '');
            }, $tpl));
        }
        $row .= '<td' . $order . '>' . $text . '</td>';
    }

    // status
    if ($yes($showStatus)) {
        $row .= '<td class="am-status"><span class="am-badge am-badge-' . $status . '">' . $h($statusLabels[$status]) . '</span></td>';
    }

    // actions
    $actions = '';
    if ($yes($EnablePreview)) {
        $actions .= '<a class="btn btn-sm btn-info" href="' . $siteUrl . 'index.php?id=' . $id . '" target="_blank" title="' . $h($previewTitle) . '"><i class="fa fa-eye"></i>' . ($labels ? ' ' . $h($previewTitle) : '') . '</a> ';
    }
    if ($canEdit) {
        $actions .= $link('index.php?a=27&id=' . $id, $editTitle, 'fa-pencil-square-o', '<i class="fa fa-pencil"></i>' . ($labels ? ' ' . $h($editTitle) : ''), 'btn btn-sm btn-success', $useModal) . ' ';
    }
    if ($yes($EnableDelete) && $canDelete) {
        if ($deleted) {
            $actions .= '<a class="btn btn-sm btn-warning am-undelete" href="javascript:;" title="' . $h($_AMlang['undelete']) . '"><i class="fa fa-undo"></i>' . ($labels ? ' ' . $h($_AMlang['undelete']) : '') . '</a>';
        } else {
            $actions .= '<a class="btn btn-sm btn-danger am-delete" href="javascript:;" title="' . $h($deleteTitle) . '"><i class="fa fa-trash"></i>' . ($labels ? ' ' . $h($deleteTitle) : '') . '</a>';
        }
    }
    $row .= '<td class="am-actions">' . $actions . '</td>';
    $row .= '</tr>';

    $data['am_row'] = $row;
    return $data;
};

/* ---------------------------------------------------------------
   DocLister
--------------------------------------------------------------- */
// NOTE: $params may already exist in the module scope (module properties), so it must be reset
$params = array();
$params['id']        = 'articlemanager';
$params['debug']     = '0';
$params['parents']   = implode(',', $parents);
$params['depth']     = $dittolevel;
$params['display']   = (strtolower($ListItems) === 'all') ? '0' : (string)(int)$ListItems; // DocLister: 0 = all documents
$params['orderBy']   = $orderBy . ' ' . $orderDir;
$params['tvPrefix']  = '';
$params['tvList']    = implode(',', $tvNames);
$params['tpl']       = '@CODE:[+am_row+]';
$params['noneTPL']   = '@CODE:<!--am-none-->';
$params['prepare']   = $prepare;
$params['showNoPublish'] = $yes($showPublishedOnly) ? '0' : '1';
if ($yes($hideFolders)) {
    $params['addWhereList'] = 'c.isfolder=0';
}
if ($DLFilter !== '') {
    $params['filters'] = $DLFilter;
}

$list = (string)$modx->runSnippet('DocLister', $params);
$notice = '';
if (trim($list) === '') {
    $notice = '<div class="alert alert-danger">' . $h($_AMlang['doclister_missing']) . '</div>';
}
$list = str_replace('<!--am-none-->', '', $list);

/* ---------------------------------------------------------------
   Export buttons
--------------------------------------------------------------- */
$exports = array_values(array_intersect(array('csv', 'excel', 'pdf', 'print'), array_map('strtolower', array_map('trim', explode(',', $exportButtons)))));
$fileTitle = preg_replace('/[^\w\-]+/u', '-', $ArticleModuleTitle);
$jsButtons = array();
foreach ($exports as $exp) {
    $b = array(
        'extend' => ($exp === 'print') ? 'print' : $exp . 'Html5',
        'title'  => $ArticleModuleTitle,
        'exportOptions' => array('columns' => ':not(.no-export)'),
    );
    if ($exp === 'print') {
        $b['text'] = '<i class="fa fa-print"></i> ' . $h($_AMlang['print']);
    } else {
        $b['text'] = '<i class="fa fa-download"></i> ' . strtoupper($exp === 'excel' ? 'xls' : $exp);
        $b['filename'] = $fileTitle . '-export';
    }
    if ($exp === 'pdf') {
        $b['orientation'] = 'landscape';
    }
    $jsButtons[] = $b;
}

$dtLang = $_AMlang['datatables'];
$jsonFlags = JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT | JSON_HEX_AMP | JSON_UNESCAPED_UNICODE;

/* ---------------------------------------------------------------
   Output
--------------------------------------------------------------- */
$imageHead  = $showImage ? '<th class="no-sort no-export">' . $h($ThumbnailTitle) . '</th>' : '';
$statusHead = $yes($showStatus) ? '<th>' . $h($_AMlang['status']) . '</th>' : '';

$output = '
<link rel="stylesheet" href="media/style/' . $h($manager_theme) . '/style.css">
<link rel="stylesheet" href="' . $amUrl . 'css/jquery.dataTables.min.css">
<link rel="stylesheet" href="' . $amUrl . 'css/buttons.dataTables.min.css">
<link rel="stylesheet" href="' . $amUrl . 'css/articlemanager.css">
<script src="media/script/jquery/jquery.min.js"></script>
<script src="' . $amUrl . 'js/datatables/jquery.dataTables.min.js"></script>';
if (!empty($exports)) {
    $output .= '
<script src="' . $amUrl . 'js/datatables/dataTables.buttons.min.js"></script>
<script src="' . $amUrl . 'js/datatables/buttons.html5.min.js"></script>';
}
if (in_array('excel', $exports, true)) {
    $output .= '
<script src="' . $amUrl . 'js/datatables/jszip.min.js"></script>';
}
if (in_array('pdf', $exports, true)) {
    $output .= '
<script src="' . $amUrl . 'js/datatables/pdfmake.min.js"></script>
<script src="' . $amUrl . 'js/datatables/vfs_fonts.js"></script>';
}
if (in_array('print', $exports, true)) {
    $output .= '
<script src="' . $amUrl . 'js/datatables/buttons.print.min.js"></script>';
}

// OnManagerMainFrameHeaderHTMLBlock
$evtOut = $modx->invokeEvent('OnManagerMainFrameHeaderHTMLBlock');
$output .= is_array($evtOut) ? implode("\n", $evtOut) : '';

$output .= '
<h1><i class="fa ' . $ArticleModuleIcon . '"></i>' . $h($ArticleModuleTitle) . '</h1>
<div id="ArticleManager" class="tab-page">
  <div class="am-navbar">' . $navbar . '</div>
  ' . $notice . '
  <div class="am-table-wrap">
    <table id="ArticleManagerTable" class="display am-table" style="width:100%">
      <thead>
        <tr>
          <th class="am-id">ID</th>
          ' . $imageHead . '
          ' . $thColumns . '
          ' . $statusHead . '
          <th class="no-sort no-export am-actions">' . $h($_AMlang['actions']) . '</th>
        </tr>
      </thead>
      <tbody>
' . $list . '
      </tbody>
    </table>
  </div>
</div>
<script>
(function($){
    var AM = {
        token: "' . $jsEsc($csrfToken) . '",
        storageKey: "' . $storageKey . '",
        managerUrl: "' . $jsEsc(MODX_MANAGER_URL) . '",
        confirmDelete: "' . $jsEsc($_AMlang['confirm_delete']) . '",
        confirmUndelete: "' . $jsEsc($_AMlang['confirm_undelete']) . '"
    };

    // EvoFLAT dark mode
    try {
        if (window.parent && window.parent.document.body.classList.contains("darkness")) {
            document.body.classList.add("darkness");
        }
    } catch (err) {}

    // Evo modal window (Evo 1.4+), with fallback to the main frame
    window.ArticleManagerModal = function (url, title, icon) {
        try {
            if (parent.modx && typeof parent.modx.popup === "function") {
                parent.modx.popup({url: AM.managerUrl + url, title1: title, icon: icon, iframe: "iframe", selector2: ".tab-page>.container", position: "center center", width: "80%", height: "80%", wrap: "body", hide: 0, hover: 0, overlay: 1, overlayclose: 1});
                return;
            }
        } catch (err) {}
        window.location.href = url;
    };
    // images and files browser
    window.ArticleManagerBrowser = function (type, title) {
        var url = "media/browser/mcpuk/browse.php?type=" + type;
        try {
            if (parent.modx && typeof parent.modx.popup === "function") {
                parent.modx.popup({url: AM.managerUrl + url, title1: title, icon: "fa-folder-open", iframe: "iframe", position: "center center", width: "80%", height: "80%", wrap: "body", hide: 0, hover: 0, overlay: 1, overlayclose: 1});
                return;
            }
        } catch (err) {}
        window.open(url, "ArticleManagerBrowser", "width=960,height=600,scrollbars=yes,resizable=yes");
    };

    function refresh() {
        try {
            if (parent.modx && parent.modx.tree && typeof parent.modx.tree.restoreTree === "function") {
                parent.modx.tree.restoreTree();
            }
        } catch (err) {}
        setTimeout(function () { window.location.reload(); }, 600);
    }

    $(function () {
        // dropdowns
        $(document).on("click", ".am-dropdown-toggle", function (e) {
            e.preventDefault();
            e.stopPropagation();
            var $dd = $(this).closest(".am-dropdown");
            $(".am-dropdown").not($dd).removeClass("open");
            $dd.toggleClass("open");
        });
        $(document).on("click", function () { $(".am-dropdown").removeClass("open"); });

        var buttons = ' . json_encode($jsButtons, $jsonFlags) . ';
        var lang = ' . json_encode($dtLang, $jsonFlags) . ';
        var options = {
            order: [],
            pageLength: ' . $pageLength . ',
            lengthMenu: [[10, 25, 50, 100, -1], [10, 25, 50, 100, lang.all]],
            autoWidth: false,
            language: lang,
            columnDefs: [{targets: "no-sort", orderable: false, searchable: false}],
            stateSave: true,
            stateDuration: -1,
            stateSaveCallback: function (settings, data) {
                try { sessionStorage.setItem(AM.storageKey, JSON.stringify(data)); } catch (err) {}
            },
            stateLoadCallback: function () {
                try { return JSON.parse(sessionStorage.getItem(AM.storageKey)); } catch (err) { return null; }
            },
            dom: buttons.length ? "<\'am-dt-top\'Bfl>rt<\'am-dt-bottom\'ip>" : "<\'am-dt-top\'fl>rt<\'am-dt-bottom\'ip>"
        };
        if (buttons.length) {
            options.buttons = buttons;
        }
        var table = $("#ArticleManagerTable").DataTable(options);

        // delete / undelete
        $("#ArticleManagerTable").on("click", ".am-delete, .am-undelete", function (e) {
            e.preventDefault();
            var $tr = $(this).closest("tr");
            var id = parseInt($tr.data("id"), 10);
            var undelete = $(this).hasClass("am-undelete");
            if (!id || !window.confirm((undelete ? AM.confirmUndelete : AM.confirmDelete) + " (ID " + id + ")")) {
                return;
            }
            var data = AM.token !== "" ? {_token: AM.token} : {};
            $.post("index.php?a=" + (undelete ? 63 : 6) + "&id=" + id, data).always(refresh);
        });
    });
})(jQuery);
</script>';

return $output;
