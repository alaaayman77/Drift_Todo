//
//  ViewController.h
//  todo_app
//
//  Created by Alaa Ayman on 26/04/2026.
//

#import <UIKit/UIKit.h>

@interface ViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, UISearchBarDelegate>
@property (nonatomic, strong) UISearchBar *searchBar;
@property (nonatomic, strong) NSString *searchQuery;

@end

