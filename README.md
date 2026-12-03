# cui-news
A python terminal base news scrap script.

## Over view 
This program runs in the Terminal and displays news about four countries around the world, as seen from within or from outside those countries.

## Usage

git clone https://github.com/eeemo-hoge/cui-news  

cd v.x.x

python news.py [options]

### Options:
1. -c [jp,us,ru,cn]
       Specify the country for the news feed.
       For example, the items listed above can be used as arguments to disseminate information about Japan, the United States, Russia, and China.

2. -n [x ~ y]
       The “x to y” specifies the number of lines to display.
For example, the command [python news.py -c jp -n 10] displays 10 lines of Japanese news. The number is the initial value; after that, the program outputs one or two lines at a time to the terminal.

### Other functions explanations.

1. It includes a feature that saves automatically retrieved news articles, so you can search them later using grep. The files are stored in the directory under [.local/share/news/archive].

2. If you want to recursively search a folder for “virus” using grep, for example, enter the following command in the terminal: [grep -riE 'ウイルス|virus' "$HOME/.local/share/news/archive"]].

## Features
- CUI base.
- Options functions system.
- local save function system.

## Vision

Personally, at this stage, I find the text a bit too stiff, which makes it tiring to read, so I plan to add a feature that allows for a slightly softer rendering.

## Images

### wall preview
![wall preview](Images/wall-preview.jpg)

### phone preview
![phone preview](Images/phone-preview.png)

## License is MIT.
