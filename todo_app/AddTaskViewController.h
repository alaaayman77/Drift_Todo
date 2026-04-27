//
//  AddTaskViewController.h
//  todo_app
//
//  Created by Alaa Ayman on 27/04/2026.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AddTaskViewController : UIViewController
@property (nonatomic, copy) void (^onTaskAdded)(void);
@end

NS_ASSUME_NONNULL_END
